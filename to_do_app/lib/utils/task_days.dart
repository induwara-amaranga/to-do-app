import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/sync/repeat_series.dart';

/// Which day a task is due on, as the user sees it, and moving it to another
/// day. Due dates are stored as UTC values; a task with a time is placed on
/// the user's local day (tz.local). A task with a date but no time has no
/// instant to convert, so its date is taken as written.
class TaskDays {
  /// The task's due day (a local date at midnight), or null if it has none.
  static DateTime? dueDay(Task t) {
    final date = t.dueDate;
    if (date == null || date.isEmpty || date == '0000-00-00') return null;
    if (t.dueTime == null || t.dueTime!.isEmpty) {
      final d = DateTime.tryParse(date);
      return d == null || d.year < 1971 ? null : DateTime(d.year, d.month, d.day);
    }
    final due = RepeatSeries.dueUtc(t);
    if (due == null) return null;
    return _day(RepeatSeries.toWall(due));
  }

  /// Today in the user's zone (midnight).
  static DateTime today({DateTime? nowUtc}) =>
      _day(RepeatSeries.toWall(nowUtc ?? DateTime.now().toUtc()));

  /// Puts [t] on [day] (a local date), keeping its time of day. A task with
  /// no time, or no date at all, just gets the date.
  static void setDay(Task t, DateTime day) {
    String two(int v) => v.toString().padLeft(2, '0');
    String date(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';
    final due = RepeatSeries.dueUtc(t);
    if (t.dueTime == null || t.dueTime!.isEmpty || due == null) {
      t.dueDate = date(day);
      return;
    }
    final wall = RepeatSeries.toWall(due);
    final utc = RepeatSeries.fromWall(
      DateTime(day.year, day.month, day.day, wall.hour, wall.minute),
    );
    t.dueDate = date(utc);
    t.dueTime = '${two(utc.hour)}:${two(utc.minute)}';
  }

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
}
