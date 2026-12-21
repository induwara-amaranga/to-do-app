import 'dart:async';

import 'package:to_do_app/models/settings.dart';
import 'package:to_do_app/services/ai_task_service.dart';
import 'package:to_do_app/services/quick_add_parser.dart';
import 'package:to_do_app/utils/date_time_utils.dart';

/// How a copied text became a task.
class ClipboardTaskResult {
  /// The new task, in the shape `TaskPage.saveNewTask` takes (the same map
  /// the new-task sheet saves).
  final Map<String, dynamic> details;

  /// True when Gemini read the text; false when the local quick-add parser
  /// did, because AI isn't set up, is off, or failed.
  final bool usedAi;

  /// Why AI wasn't used, for the confirmation message. Null with AI.
  final Object? aiError;

  const ClipboardTaskResult(this.details, {required this.usedAi, this.aiError});

  String get name => details['taskName'] as String;
}

/// Turns copied text into a task for the "AI add" home-screen widget:
/// Gemini reads it when it can (title, due date and time, priority, steps);
/// otherwise the local quick-add parser finds a date, time and repeat, and
/// the rest of the text becomes the title.
class ClipboardTask {
  /// Longest text sent to the AI; copied pages are cut to this.
  static const maxLength = 1500;

  static const aiTimeout = Duration(seconds: 25);

  static const _priorities = ['Low', 'Medium', 'High'];
  static const _repeats = ['none', 'daily', 'weekly', 'monthly', 'yearly'];
  static const _reminderTypes = ['minutes', 'hours', 'days', 'weeks', 'none'];

  /// The text as it will be read: trimmed and cut to [maxLength].
  static String clean(String text) {
    final t = text.trim();
    return t.length <= maxLength ? t : t.substring(0, maxLength);
  }

  static Future<ClipboardTaskResult> build(
    String text, {
    required AppSettings settings,
    required List<String> categories,
    DateTime? now,
    Future<Map<String, dynamic>> Function({
      required String goal,
      required String timeframe,
    })?
    generate,
  }) async {
    final input = clean(text);
    now ??= DateTime.now();
    try {
      final call = generate ?? AiTaskService.generateTasks;
      final answer = await call(
        goal:
            'Make one to-do task from this text the user copied. Keep the '
            "user's wording for the title where it works. Text: $input",
        timeframe: 'whatever the text says; if it gives no date, today',
      ).timeout(aiTimeout);
      final tasks = answer['tasks'];
      if (answer['success'] == true && tasks is List && tasks.isNotEmpty) {
        final first = tasks.first;
        if (first is Map) {
          return ClipboardTaskResult(
            fromAi(
              Map<String, dynamic>.from(first),
              fallbackName: input,
              settings: settings,
              categories: categories,
              now: now,
            ),
            usedAi: true,
          );
        }
      }
      throw const FormatException('The AI answer had no task');
    } catch (e) {
      return ClipboardTaskResult(
        fromText(input, settings: settings, now: now),
        usedAi: false,
        aiError: e,
      );
    }
  }

  /// A task from the AI's answer (`tasks[0]` of [AiTaskService]). Values the
  /// app doesn't know fall back to the defaults the + button uses.
  static Map<String, dynamic> fromAi(
    Map<String, dynamic> ai, {
    required String fallbackName,
    required AppSettings settings,
    required List<String> categories,
    DateTime? now,
  }) {
    now ??= DateTime.now();
    final name = (ai['task_name'] ?? ai['taskName'])?.toString().trim();
    final date = _date(ai['due_date']);
    final time = _time(ai['due_time']);
    final category = ai['category']?.toString();
    final priority = ai['priority']?.toString();
    final repeat = ai['repeat_type']?.toString().toLowerCase();
    final reminderType = ai['reminder_type']?.toString().toLowerCase();
    final reminderAmount = ai['reminder_amount'];
    final subtasks = ai['subtasks'];
    return _details(
      name: name == null || name.isEmpty ? _firstLine(fallbackName) : name,
      note: ai['task_note']?.toString() ?? '',
      date: date ?? _defaultDay(settings, now),
      time: time,
      category:
          categories.contains(category) ? category! : settings.defaultCategory,
      priority: _priorities.contains(priority) ? priority! : 'Low',
      repeatType: _repeats.contains(repeat) ? repeat! : 'none',
      reminderAmount:
          reminderAmount is int && reminderAmount >= 0
              ? reminderAmount
              : int.tryParse(settings.reminderTime) ?? 0,
      reminderType:
          _reminderTypes.contains(reminderType)
              ? reminderType!
              : settings.reminderTypeNormalized,
      starred: ai['is_starred'] == true,
      subtasks: [
        if (subtasks is List)
          for (final s in subtasks)
            if (s is Map && (s['name']?.toString().trim() ?? '').isNotEmpty)
              {'name': s['name'].toString().trim(), 'completed': false},
      ],
    );
  }

  /// A task read by the local parser: "Dentist tomorrow 3pm" → "Dentist",
  /// due tomorrow at 15:00. Longer copied text keeps its first line as the
  /// title and the whole text as the note.
  static Map<String, dynamic> fromText(
    String text, {
    required AppSettings settings,
    DateTime? now,
  }) {
    now ??= DateTime.now();
    final input = clean(text);
    final firstLine = _firstLine(input);
    final parsed = QuickAddParser.parse(firstLine, now: now);
    final title = parsed.title.trim().isEmpty ? firstLine : parsed.title.trim();
    final time =
        parsed.hour == null
            ? null
            : DateTime(1970, 1, 1, parsed.hour!, parsed.minute ?? 0);
    return _details(
      name: title,
      note: input == firstLine ? '' : input,
      date: parsed.date ?? _defaultDay(settings, now),
      time: time,
      category: settings.defaultCategory,
      priority: 'Low',
      repeatType: parsed.rule?.repeatType ?? 'none',
      rrule: parsed.rule?.toString(),
      reminderAmount: int.tryParse(settings.reminderTime) ?? 0,
      reminderType: settings.reminderTypeNormalized,
      starred: false,
      subtasks: const [],
    );
  }

  // parseDate(null) is 1970-01-01, not null; empty and bad values are null.
  static DateTime? _date(Object? v) {
    final s = v?.toString().trim() ?? '';
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s)) return null;
    return DateTimeUtilsHelper.parseDate(s);
  }

  static DateTime? _time(Object? v) {
    final s = v?.toString().trim() ?? '';
    if (!RegExp(r'^\d{1,2}:\d{2}$').hasMatch(s)) return null;
    return DateTimeUtilsHelper.parseTime(s.padLeft(5, '0'));
  }

  static String _firstLine(String text) {
    final line = text
        .split('\n')
        .map((l) => l.trim())
        .firstWhere((l) => l.isNotEmpty, orElse: () => text.trim());
    return line.length <= 120 ? line : '${line.substring(0, 117)}…';
  }

  static DateTime _defaultDay(AppSettings settings, DateTime now) =>
      settings.defaultDueDate == 'Tomorrow'
          ? now.add(const Duration(days: 1))
          : now;

  /// The same map the new-task sheet saves: local date and time combined,
  /// stored in UTC; no time means 23:59, as in the sheet.
  static Map<String, dynamic> _details({
    required String name,
    required String note,
    required DateTime date,
    required DateTime? time,
    required String category,
    required String priority,
    required String repeatType,
    String? rrule,
    required int reminderAmount,
    required String reminderType,
    required bool starred,
    required List<Map<String, dynamic>> subtasks,
  }) {
    final utc = DateTimeUtilsHelper.toUtcUsingLocal(
      DateTimeUtilsHelper.combineDateAndTime(date, time),
    );
    return {
      'createdAt': DateTime.now().toUtc().toString(),
      'isStarred': starred.toString(),
      'taskName': name,
      'taskNote': note,
      'dueDate': DateTimeUtilsHelper.formatDate(utc),
      'dueTime': DateTimeUtilsHelper.formatTime(utc),
      'taskCategory': category,
      'taskPriority': priority,
      'repeatType': repeatType,
      // A rule the parser found (e.g. every Mon and Wed); saveNewTask
      // prefers it over repeatType.
      'rrule': rrule,
      'remainderAmount': reminderAmount,
      'remainderType': reminderType,
      'subTasks': subtasks,
    };
  }
}
