import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/services/overdue_service.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/utils/task_days.dart';

/// What the morning plan shows.
class DailyPlan {
  /// Open tasks due today (repeating ones included).
  final List<Task> today;

  /// Open one-off tasks due on an earlier day.
  final List<Task> overdue;

  /// A few open one-off tasks worth pulling into today: due in the next
  /// week, or with no date at all; starred and high priority first.
  final List<Task> suggested;

  const DailyPlan({required this.today, required this.overdue, required this.suggested});

  bool get isEmpty => today.isEmpty && overdue.isEmpty && suggested.isEmpty;
}

class DailyPlanService {
  static const suggestionDays = 7;
  static const maxSuggested = 5;

  static DailyPlan build(Iterable<Task> tasks, {DateTime? nowUtc}) {
    final today = TaskDays.today(nowUtc: nowUtc);
    final horizon = today.add(const Duration(days: suggestionDays));
    final dueToday = <Task>[];
    final overdue = <Task>[];
    final candidates = <Task>[];
    for (final t in tasks) {
      if (t.completed) continue;
      final day = TaskDays.dueDay(t);
      if (day == today) {
        dueToday.add(t);
      } else if (OverdueService.isOverdue(t, nowUtc: nowUtc)) {
        overdue.add(t);
      } else if (RepeatSeries.ruleOf(t) == null &&
          (day == null || (day.isAfter(today) && !day.isAfter(horizon)))) {
        candidates.add(t);
      }
    }
    int byTime(Task a, Task b) =>
        (RepeatSeries.dueUtc(a) ?? DateTime(9999)).compareTo(RepeatSeries.dueUtc(b) ?? DateTime(9999));
    dueToday.sort(byTime);
    overdue.sort(byTime);
    candidates.sort((a, b) {
      final s = _score(b).compareTo(_score(a));
      if (s != 0) return s;
      // Sooner first; undated last.
      final da = TaskDays.dueDay(a), dbd = TaskDays.dueDay(b);
      if (da == null || dbd == null) return da == null ? (dbd == null ? 0 : 1) : -1;
      return da.compareTo(dbd);
    });
    return DailyPlan(
      today: dueToday,
      overdue: overdue,
      suggested: candidates.take(maxSuggested).toList(),
    );
  }

  static int _score(Task t) =>
      (t.isStarred ? 4 : 0) +
      switch (t.priority) {
        'High' => 2,
        'Medium' => 1,
        _ => 0,
      };

  /// Moves one-off [task] to [day] (local date), keeping its time, and saves.
  /// A task with no date gets [day]. Repeating tasks are never moved here.
  static Future<bool> moveTo(ToDoDataBase db, Task task, DateTime day) async {
    if (RepeatSeries.ruleOf(task) != null && RepeatSeries.dueUtc(task) != null) return false;
    TaskDays.setDay(task, day);
    final i = db.toDoList.indexOf(task);
    if (i >= 0) await db.saveTasksAt([i]);
    return true;
  }

  static Future<bool> doToday(ToDoDataBase db, Task task, {DateTime? nowUtc}) =>
      moveTo(db, task, TaskDays.today(nowUtc: nowUtc));
}
