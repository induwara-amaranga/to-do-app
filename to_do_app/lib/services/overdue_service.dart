import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/sync/repeat_series.dart';

/// A task's due date and time before "Move to today", so Undo can put it back.
typedef OverdueUndo = ({String id, String? dueDate, String? dueTime});

/// "Move overdue to today": every open one-off task due on an earlier day
/// moves to today at the same time of day. Repeating tasks are left alone
/// (they already roll forward to their next occurrence on their own).
class OverdueService {
  /// Whether [t] is an open one-off task due before today (user's zone).
  static bool isOverdue(Task t, {DateTime? nowUtc}) {
    if (t.completed || RepeatSeries.ruleOf(t) != null) return false;
    final due = RepeatSeries.dueUtc(t);
    if (due == null) return false;
    final today = _day(RepeatSeries.toWall(nowUtc ?? DateTime.now().toUtc()));
    return _day(RepeatSeries.toWall(due)).isBefore(today);
  }

  static List<Task> overdue(Iterable<Task> tasks, {DateTime? nowUtc}) =>
      tasks.where((t) => isOverdue(t, nowUtc: nowUtc)).toList();

  /// Moves [tasks] (the overdue ones among them) to today and saves them.
  /// Returns what is needed to undo it.
  static Future<List<OverdueUndo>> moveToToday(
    ToDoDataBase db,
    Iterable<Task> tasks, {
    DateTime? nowUtc,
  }) async {
    final now = nowUtc ?? DateTime.now().toUtc();
    final today = _day(RepeatSeries.toWall(now));
    final undo = <OverdueUndo>[];
    final moved = <Task>[];
    for (final t in tasks) {
      if (!isOverdue(t, nowUtc: now)) continue;
      undo.add((id: t.id, dueDate: t.dueDate, dueTime: t.dueTime));
      String two(int v) => v.toString().padLeft(2, '0');
      String date(DateTime d) =>
          '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';
      if (t.dueTime == null || t.dueTime!.isEmpty) {
        t.dueDate = date(today); // no time of day: just the day moves
      } else {
        final wall = RepeatSeries.toWall(RepeatSeries.dueUtc(t)!);
        final utc = RepeatSeries.fromWall(
          DateTime(today.year, today.month, today.day, wall.hour, wall.minute),
        );
        t.dueDate = date(utc);
        t.dueTime = '${two(utc.hour)}:${two(utc.minute)}';
      }
      moved.add(t);
    }
    if (moved.isNotEmpty) await db.saveTasksAt(moved.map(db.toDoList.indexOf));
    return undo;
  }

  /// Puts tasks moved by [moveToToday] back on their old dates.
  static Future<List<Task>> undo(ToDoDataBase db, List<OverdueUndo> undo) async {
    final restored = <Task>[];
    for (final u in undo) {
      final t = db.toDoList.where((x) => x.id == u.id).firstOrNull;
      if (t == null) continue;
      t.dueDate = u.dueDate;
      t.dueTime = u.dueTime;
      restored.add(t);
    }
    if (restored.isNotEmpty) await db.saveTasksAt(restored.map(db.toDoList.indexOf));
    return restored;
  }

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
}
