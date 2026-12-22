import 'dart:async';

import 'package:to_do_app/l10n/app_localizations.dart';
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

  /// The kind of task the AI saw (one of [AiTaskService.taskTypes]); null
  /// without AI.
  final String? taskType;

  const ClipboardTaskResult(
    this.details, {
    required this.usedAi,
    this.aiError,
    this.taskType,
  });

  String get name => details['taskName'] as String;

  /// "Added …", saying why AI wasn't used when the limit or a busy model
  /// was the reason.
  String doneMessage(AppLocalizations l) {
    if (usedAi) return l.aiAddDone(name);
    final kind = aiError == null ? null : AiTaskService.limitKind(aiError!);
    if (kind is AiQuotaException) return l.aiAddDoneQuota(name);
    if (kind is AiBusyException) return l.aiAddDoneBusy(name);
    return l.aiAddDoneWithoutAi(name);
  }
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
        goal: goalFor(input),
        timeframe: 'whatever the text says; if it gives no date, today',
      ).timeout(aiTimeout);
      final tasks = answer['tasks'];
      if (answer['success'] == true && tasks is List && tasks.isNotEmpty) {
        final first = tasks.first;
        if (first is Map) {
          final type = first['task_type']?.toString();
          return ClipboardTaskResult(
            taskType: AiTaskService.taskTypes.contains(type) ? type : null,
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

  /// What the AI is asked: find the kind of task first, then title it the
  /// way that kind is usually written.
  static String goalFor(String input) => '''
Make one to-do task from this text the user wrote or copied.
First decide its task_type:
- holiday: a public, religious or school holiday, or a day off
- birthday: someone's birthday
- trip: travel, a journey, a vacation or an outing to a place
- meeting: a meeting, call, interview or appointment with someone
- assignment: homework, coursework, a project, report or exam to prepare
- time_with_close_ones: time with family, friends or a partner (dinner, visit, movie, call home)
- celebration: a party, wedding, anniversary, graduation or other celebration
- other: anything else
Then write task_name in the style of that type, short and natural, using the real names, places and subjects from the text (never placeholders):
- holiday: the holiday's name, e.g. "Poya Day holiday", "Christmas Day"
- birthday: "<Name>'s birthday", e.g. "Amma's birthday"; add "Buy gift" style steps as subtasks only if the text asks
- trip: "Trip to <place>", e.g. "Trip to Ella"
- meeting: "Meeting with <who>" or "<Topic> meeting", e.g. "Meeting with Dr. Perera", "Project kickoff meeting"
- assignment: "<Subject> assignment: <what>", e.g. "Physics assignment: lab report"
- time_with_close_ones: "<Activity> with <who>", e.g. "Dinner with family", "Movie night with Kasun"
- celebration: "<Whose> <occasion>", e.g. "Nimal's wedding", "Mom and Dad's anniversary"
- other: a short action, e.g. "Pay electricity bill"
Birthdays, anniversaries and fixed-date holidays repeat yearly unless the text says otherwise.
Use category Work for meetings, Study for assignments and Personal for the other types (when those fit).
Text: $input''';

  /// Category for a [type] the AI named, when it gave no usable category.
  static String? categoryForType(String? type, List<String> categories) {
    final want = switch (type) {
      'meeting' => 'Work',
      'assignment' => 'Study',
      'holiday' ||
      'birthday' ||
      'trip' ||
      'time_with_close_ones' ||
      'celebration' => 'Personal',
      _ => null,
    };
    return want != null && categories.contains(want) ? want : null;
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
          categories.contains(category)
              ? category!
              : categoryForType(ai['task_type']?.toString(), categories) ??
                  settings.defaultCategory,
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
