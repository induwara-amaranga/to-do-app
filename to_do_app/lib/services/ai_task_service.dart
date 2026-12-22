import 'dart:async';
import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;
import 'package:to_do_app/l10n/app_localizations.dart';
import 'package:to_do_app/services/ai_settings.dart';
import 'package:to_do_app/services/firebase_setup.dart';

/// AI task generation through Firebase AI Logic (Gemini Developer API).
/// Model, prompt and an on/off switch come from Remote Config ([AiSettings]).
///
/// Replaces the old Supabase Edge Function: the app calls Gemini directly,
/// Firebase holds the API key and App Check keeps other apps off the quota.
/// The answer keeps the Edge Function's shape, `{success: true, tasks: [...]}`,
/// so the task sheet and "Split into steps" read it unchanged.
class AiTaskService {
  /// Call AI generation.
  static Future<Map<String, dynamic>> generateTasks({
    required String goal,
    required String timeframe,
  }) async {
    await FirebaseSetup.init().catchError((_) {});
    if (!FirebaseSetup.ready) {
      throw const AiNotSetUpException();
    }
    final settings = AiSettings.current();
    if (!settings.enabled) {
      throw const AiDisabledException();
    }
    // Right after the usage limit was hit, don't send requests that will
    // only fail again; callers fall back at once (AI add uses the parser).
    if (isPaused) throw const AiQuotaException();
    final prompt = buildPrompt(
      goal: goal,
      timeframe: timeframe,
      now: DateTime.now().toLocal(),
      template: settings.promptTemplate,
    );
    Future<Map<String, dynamic>> run(FirebaseAI ai) async {
      final gemini = ai.generativeModel(
        model: settings.model,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          responseSchema: taskListSchema,
          // A short JSON list needs little reasoning; full thinking made
          // answers take minutes when the service was busy.
          thinkingConfig: ThinkingConfig.withThinkingLevel(ThinkingLevel.low),
        ),
      );
      final response = await gemini
          .generateContent([Content.text(prompt)])
          .timeout(timeout, onTimeout: () => throw const AiTimeoutException());
      return parseResponse(response.text);
    }

    if (!_skipAppCheck) {
      try {
        return await run(FirebaseAI.googleAI());
      } catch (e) {
        if (e is AiTimeoutException) rethrow;
        throwIfLimited(e, settings.model);
        if (!isAppCheckFailure(e)) {
          // The UI shows a short message; the cause is only in the debug log.
          debugPrint('AI call failed (model ${settings.model}): $e');
          throw Exception('Error during AI call: $e');
        }
        debugPrint('App Check token unavailable ($e); retrying without it');
      }
    }
    // This install has no valid App Check token (a debug build whose token
    // is not registered, or a sideloaded release build). The plugin aborts
    // before sending in that case, so ask through a Firebase app without
    // App Check: Firebase accepts it only while App Check is not enforced
    // for AI Logic, so this never gets around enforcement.
    try {
      final result = await run(FirebaseAI.googleAI(app: await _appWithoutAppCheck()));
      _skipAppCheck = true;
      return result;
    } on AiTimeoutException {
      rethrow;
    } catch (e) {
      _skipAppCheck = false;
      throwIfLimited(e, settings.model);
      debugPrint('AI call without App Check failed (model ${settings.model}): $e');
      if (isAppCheckFailure(e)) throw const AiAppCheckException();
      throw Exception('Error during AI call: $e');
    }
  }

  /// After the usage limit is hit, AI calls fail at once for this long.
  static const quotaPause = Duration(minutes: 5);

  static DateTime? _pausedUntil;

  /// The time, replaceable in tests.
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  @visibleForTesting
  static void resetPause() => _pausedUntil = null;

  /// True during the [quotaPause] after a usage-limit error.
  static bool get isPaused {
    final until = _pausedUntil;
    return until != null && clock().isBefore(until);
  }

  /// Throws [AiQuotaException] or [AiBusyException] if [e] is one of those
  /// (and starts the pause after a usage-limit error).
  @visibleForTesting
  static void throwIfLimited(Object e, String model) {
    final kind = limitKind(e);
    if (kind == null) return;
    debugPrint('AI call refused (model $model): $e');
    if (kind is AiQuotaException) _pausedUntil = clock().add(quotaPause);
    throw kind;
  }

  /// [e] as [AiQuotaException] (usage limit / rate limit, HTTP 429) or
  /// [AiBusyException] (model overloaded or unavailable, HTTP 503), or null
  /// for anything else.
  static Exception? limitKind(Object e) {
    if (e is AiQuotaException || e is QuotaExceeded) {
      return const AiQuotaException();
    }
    if (e is AiBusyException) return const AiBusyException();
    final text = '$e'.toLowerCase();
    if (text.contains('resource_exhausted') ||
        text.contains('quota') ||
        text.contains('rate limit') ||
        text.contains('too many requests') ||
        RegExp(r'\b429\b').hasMatch(text)) {
      return const AiQuotaException();
    }
    if (text.contains('overloaded') ||
        text.contains('unavailable') ||
        RegExp(r'\b503\b').hasMatch(text)) {
      return const AiBusyException();
    }
    return null;
  }

  /// What to tell the user when an AI call failed with [e].
  static String messageFor(Object? e, AppLocalizations l) => switch (e) {
    AiNotSetUpException() => l.taskEditAiNotSetUp,
    AiDisabledException() => l.taskEditAiTurnedOff,
    AiAppCheckException() => l.aiAppCheckFailed,
    AiQuotaException() => l.aiQuotaReached,
    AiBusyException() => l.aiBusy,
    AiTimeoutException() || TimeoutException() => l.aiTimedOut,
    _ => l.aiButtonNetworkError,
  };

  /// Longest wait for one answer before giving up.
  static const timeout = Duration(seconds: 60);

  /// Set once a call without App Check worked, so later calls skip the
  /// failing token request (reset when such a call fails).
  static bool _skipAppCheck = false;
  static FirebaseApp? _plainApp;

  /// A second Firebase app with the same project settings and no App Check
  /// registered on it.
  static Future<FirebaseApp> _appWithoutAppCheck() async {
    const name = 'ai-without-app-check';
    if (_plainApp != null) return _plainApp!;
    for (final app in Firebase.apps) {
      if (app.name == name) return _plainApp = app;
    }
    return _plainApp = await Firebase.initializeApp(
      name: name,
      options: Firebase.app().options,
    );
  }

  /// Whether [e] means App Check refused this app: the token request failed
  /// on the device, or Firebase rejected the request for lack of one.
  @visibleForTesting
  static bool isAppCheckFailure(Object e) {
    if (e is FirebaseException && e.plugin == 'firebase_app_check') return true;
    final text = '$e'.toLowerCase();
    return text.contains('firebase_app_check') ||
        text.contains('app attestation failed') ||
        text.contains('app check');
  }

  /// The prompt: [template] from Remote Config with {goal}, {timeframe} and
  /// {now} filled in, or the built-in one (the Edge Function's) when empty.
  static String buildPrompt({
    required String goal,
    required String timeframe,
    required DateTime now,
    String template = '',
  }) {
    if (template.isNotEmpty) {
      return template
          .replaceAll('{goal}', goal)
          .replaceAll('{timeframe}', timeframe)
          .replaceAll('{now}', '$now');
    }
    return builtInPrompt(goal: goal, timeframe: timeframe, now: now);
  }

  static String builtInPrompt({
    required String goal,
    required String timeframe,
    required DateTime now,
  }) => '''
Generate only one complete to-do-list task for this user. Add the steps as subtasks; don't create many tasks.

Goal: $goal
Timeframe: $timeframe (use it to decide the due date; use the current timestamp below so the due date and time are never before now)
Current timestamp: $now (YYYY-MM-DD HH:MM:SS, the user's local date and time)
All due_date and due_time values must be after the current date and time.
due_date and due_time of subtasks can't be after those of the main task.
The reminder time is decided from the due time, reminder_amount and reminder_type.

Make task_name short, friendly and easy to understand.
category is one of: None, Work, Personal, Study, Others.
Return the task as a JSON array with exactly one element.
''';

  /// What Gemini must return: the same fields the Edge Function asked for.
  static final taskListSchema = Schema.array(
    items: Schema.object(
      properties: {
        'task_name': Schema.string(),
        'task_note': Schema.string(),
        'due_date': Schema.string(description: 'YYYY-MM-DD'),
        'due_time': Schema.string(description: 'HH:MM, 24-hour'),
        'category': Schema.string(),
        'priority': Schema.enumString(enumValues: ['Low', 'Medium', 'High']),
        'repeat_type': Schema.enumString(
          enumValues: ['none', 'daily', 'weekly', 'monthly', 'yearly'],
        ),
        'reminder_amount': Schema.integer(),
        'reminder_type': Schema.enumString(
          enumValues: ['minutes', 'hours', 'days', 'weeks', 'none'],
        ),
        'is_starred': Schema.boolean(),
        // What kind of task it is; AI add titles the task by it.
        'task_type': Schema.enumString(enumValues: taskTypes),
        'subtasks': Schema.array(
          items: Schema.object(
            properties: {
              'name': Schema.string(),
              'done': Schema.boolean(),
              'due_date': Schema.string(description: 'YYYY-MM-DD'),
              'due_time': Schema.string(description: 'HH:MM, 24-hour'),
            },
            optionalProperties: ['due_date', 'due_time'],
          ),
        ),
      },
      optionalProperties: ['task_note', 'subtasks', 'task_type'],
    ),
  );

  /// The kinds of task the AI can name in `task_type`.
  static const taskTypes = [
    'holiday',
    'birthday',
    'trip',
    'meeting',
    'assignment',
    'time_with_close_ones',
    'celebration',
    'other',
  ];

  /// Turns the model's text into `{success: true, tasks: [...]}`. Tolerates a
  /// Markdown code fence and a single object instead of an array.
  static Map<String, dynamic> parseResponse(String? text) {
    if (text == null || text.trim().isEmpty) {
      throw const FormatException('No AI content returned.');
    }
    final cleaned = text
        .replaceFirst(RegExp(r'^\s*```(json)?', caseSensitive: false), '')
        .replaceFirst(RegExp(r'```\s*$'), '')
        .trim();
    final decoded = jsonDecode(cleaned);
    final tasks = decoded is List
        ? decoded
        : decoded is Map && decoded['tasks'] is List
        ? decoded['tasks'] as List
        : [decoded];
    return {'success': true, 'tasks': tasks};
  }
}

/// The AI usage limit of the Firebase project was reached (shared by every
/// user of the app); it resets later.
class AiQuotaException implements Exception {
  const AiQuotaException();
  @override
  String toString() => 'AI has reached its usage limit.';
}

/// The model is overloaded or unavailable for a moment.
class AiBusyException implements Exception {
  const AiBusyException();
  @override
  String toString() => 'AI is busy right now.';
}

/// AI was switched off in Remote Config (`ai_enabled` = false).
class AiDisabledException implements Exception {
  const AiDisabledException();
  @override
  String toString() => 'AI is turned off for now.';
}

/// The model did not answer within [AiTaskService.timeout].
class AiTimeoutException implements Exception {
  const AiTimeoutException();
  @override
  String toString() => 'AI took too long to answer.';
}

/// Firebase App Check refused this install: App Check is enforced for AI
/// Logic and this build cannot prove it is the real app (an unregistered
/// debug token, or a release build not installed from Google Play).
class AiAppCheckException implements Exception {
  const AiAppCheckException();
  @override
  String toString() => 'AI could not verify this app (Firebase App Check).';
}

/// Firebase has not been configured (`flutterfire configure` not run) or
/// could not start.
class AiNotSetUpException implements Exception {
  const AiNotSetUpException();
  @override
  String toString() => 'AI is not set up yet (Firebase is not configured).';
}
