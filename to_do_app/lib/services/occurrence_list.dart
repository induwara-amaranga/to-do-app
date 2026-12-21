import 'dart:collection';

import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/sync/recurrence.dart';
import 'package:to_do_app/sync/repeat_series.dart';

/// One occurrence of a repeating task shown as its own row on the task
/// list. [day] is the occurrence's wall-clock date and time.
class Occurrence {
  final Task series;
  final DateTime day;
  const Occurrence(this.series, this.day);
}

/// Spreads repeating tasks over the task list's day groups: instead of one
/// row on its next due day, a series shows the occurrences nearest to today
/// (up to [limit] missed ones and [limit] upcoming ones; all of today's).
///
/// The series itself stands for its current due occurrence; every other
/// occurrence is a throwaway copy of it with that occurrence's date, never
/// stored. [of] says which series and day a copy stands for. The calendar
/// page does not use this: it shows every occurrence on its day.
class OccurrenceList {
  static const int limit = 50;

  static final Expando<Occurrence> _occurrence = Expando('occurrence');

  /// The series and day a row made by [expand] stands for; null for a task
  /// that is itself in the list.
  static Occurrence? of(Task t) => _occurrence[t];

  /// [tasks] with each repeating task replaced by its rows, keeping only
  /// what the list shows: open tasks and open occurrences, or (when
  /// [completed]) finished tasks and done occurrences. Order is kept;
  /// a series' rows are in date order where the series was.
  static List<Task> expand(
    Iterable<Task> tasks, {
    required bool completed,
    DateTime? nowUtc,
    int max = limit,
  }) {
    final todayWall = RepeatSeries.toWall(nowUtc ?? DateTime.now().toUtc());
    final today = DateTime(todayWall.year, todayWall.month, todayWall.day);
    final out = <Task>[];
    for (final t in tasks) {
      if (!RepeatSeries.isRepeating(t)) {
        if (t.completed == completed) out.add(t);
        continue;
      }
      if (completed) {
        _doneRows(t, today, max, out);
      } else if (!t.completed) {
        _openRows(t, today, max, out);
      }
    }
    return out;
  }

  /// Open occurrences: the [max] latest missed ones, today's, and the next
  /// [max] upcoming ones.
  static void _openRows(Task t, DateTime today, int max, List<Task> out) {
    final due = RepeatSeries.dueUtc(t)!;
    final dueKey = dateKey(RepeatSeries.toWall(due));
    final done = t.doneDates.toSet();
    final missed = ListQueue<DateTime>();
    final rest = <DateTime>[];
    var upcoming = 0;
    for (final o in RepeatSeries.wallOccurrences(t)) {
      if (done.contains(dateKey(o))) continue;
      final day = DateTime(o.year, o.month, o.day);
      if (day.isBefore(today)) {
        missed.add(o);
        if (missed.length > max) missed.removeFirst();
      } else if (day == today) {
        rest.add(o);
      } else {
        if (upcoming >= max) break;
        rest.add(o);
        upcoming++;
      }
    }
    var seriesShown = false;
    for (final o in [...missed, ...rest]) {
      if (!seriesShown && dateKey(o) == dueKey) {
        out.add(t);
        seriesShown = true;
      } else {
        out.add(_copy(t, o, done: false));
      }
    }
    // Its due occurrence fell outside the window (or was removed): the
    // series still needs a row of its own to be edited from.
    if (!seriesShown) out.add(t);
  }

  /// Done occurrences: the [max] latest up to today and the first [max]
  /// after it. An ended series stands for its last occurrence.
  static void _doneRows(Task t, DateTime today, int max, List<Task> out) {
    final done = t.doneDates.toSet();
    final due = RepeatSeries.dueUtc(t)!;
    final dueKey = t.completed ? dateKey(RepeatSeries.toWall(due)) : null;
    final todayKey = dateKey(today);
    final futureDone =
        done.where((k) => k.compareTo(todayKey) > 0).length.clamp(0, max);
    final past = ListQueue<DateTime>();
    final future = <DateTime>[];
    if (done.isNotEmpty) {
      for (final o in RepeatSeries.wallOccurrences(t)) {
        final key = dateKey(o);
        if (key.compareTo(todayKey) > 0 && future.length >= futureDone) break;
        if (!done.contains(key) || key == dueKey) continue;
        if (key.compareTo(todayKey) > 0) {
          future.add(o);
        } else {
          past.add(o);
          if (past.length > max) past.removeFirst();
        }
      }
    }
    for (final o in [...past, ...future]) {
      out.add(_copy(t, o, done: true));
    }
    if (t.completed) out.add(t);
  }

  static Task _copy(Task t, DateTime wall, {required bool done}) {
    final c = Task.fromMap(t.toMap())!;
    RepeatSeries.setDue(c, RepeatSeries.fromWall(wall));
    c.completed = done;
    _occurrence[c] = Occurrence(t, wall);
    return c;
  }
}
