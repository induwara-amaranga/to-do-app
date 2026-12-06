import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:to_do_app/services/firebase_setup.dart';

/// AI task generation through Firebase AI Logic (Gemini Developer API).
///
/// Replaces the old Supabase Edge Function: the app calls Gemini directly,
/// Firebase holds the API key and App Check keeps other apps off the quota.
/// The answer keeps the Edge Function's shape, `{success: true, tasks: [...]}`,
/// so the task sheet and "Split into steps" read it unchanged.
class AiTaskService {
  /// Override with `--dart-define=AI_MODEL=<name>` to try another Gemini model.
  static const model = String.fromEnvironment(
    'AI_MODEL',
    defaultValue: 'gemini-3.5-flash',
  );

  /// Call AI generation.
  static Future<Map<String, dynamic>> generateTasks({
    required String goal,
    required String timeframe,
  }) async {
    await FirebaseSetup.init().catchError((_) {});
    if (!FirebaseSetup.ready) {
      throw const AiNotSetUpException();
    }
    final gemini = FirebaseAI.googleAI().generativeModel(
      model: model,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: taskListSchema,
      ),
    );
    try {
      final response = await gemini.generateContent([
        Content.text(
          buildPrompt(
            goal: goal,
            timeframe: timeframe,
            now: DateTime.now().toLocal(),
          ),
        ),
      ]);
      return parseResponse(response.text);
    } on AiNotSetUpException {
      rethrow;
    } catch (e) {
      throw Exception('Error during AI call: $e');
    }
  }

  /// The prompt the Edge Function used, kept word for word in substance.
  static String buildPrompt({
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
      optionalProperties: ['task_note', 'subtasks'],
    ),
  );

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

/// Firebase has not been configured (`flutterfire configure` not run) or
/// could not start.
class AiNotSetUpException implements Exception {
  const AiNotSetUpException();
  @override
  String toString() => 'AI is not set up yet (Firebase is not configured).';
}
