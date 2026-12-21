import 'package:timezone/timezone.dart' as tz;
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/sync/recurrence.dart';

/// Status of one occurrence, for the "last 7" dots on a repeating task.
enum OccurrenceStatus { done, missed, pending }

/// A repeating task is ONE [Task]: a rule ([Task.rrule]), an anchor
/// ([Task.seriesStart]) and two sets of exceptions ([Task.exDates] removed,
/// [Task.doneDates] completed). Its [Task.dueDate]/[Task.dueTime] always hold
/// the next pending occurrence, so lists, sorting and reminders keep working
/// unchanged. Nothing here copies the task: occurrences are computed.
///
/// Times: the task stores UTC values; rules are evaluated on the user's
/// wall clock (tz.local), so "every Monday 06:00" stays on Monday across
/// daylight-saving changes and for zones far from UTC.
class RepeatSeries {
  // ─── Conversions ──────────────────────────────────────────────────────

  /// "2026-12-05" + "06:30" (UTC values) → UTC instant. Null if unusable.
  static DateTime? utcOf(String? date, String? time) {
    if (date == null || date.isEmpty || date == '0000-00-00') return null;
    final d = DateTime.tryParse(date);
    if (d == null || d.year < 1971) return null;
    var h = 23, m = 59;
    if (time != null && time.isNotEmpty && time != '24:00') {
      final parts = time.split(':');
      h = int.tryParse(parts[0]) ?? 23;
      m = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    }
    return DateTime.utc(d.year, d.month, d.day, h, m);
  }

  /// "yyyy-MM-ddTHH:mm" for a UTC instant: the canonical sync form.
  static String isoMinute(DateTime utc) {
    final u = utc.toUtc();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${u.year.toString().padLeft(4, '0')}-${two(u.month)}-${two(u.day)}T${two(u.hour)}:${two(u.minute)}';
  }

  static DateTime? parseIsoMinute(String? s) {
    if (s == null || s.isEmpty) return null;
    final v = DateTime.tryParse(s.endsWith('Z') ? s : '${s}Z');
    return v?.toUtc();
  }

  /// UTC instant → wall-clock DateTime in the user's zone.
  static DateTime toWall(DateTime utc) {
    final l = tz.TZDateTime.from(utc.toUtc(), tz.local);
    return DateTime(l.year, l.month, l.day, l.hour, l.minute);
  }

  /// Wall-clock DateTime in the user's zone → UTC instant.
  static DateTime fromWall(DateTime wall) => tz.TZDateTime(
    tz.local,
    wall.year,
    wall.month,
    wall.day,
    wall.hour,
    wall.minute,
  ).toUtc();

  /// Points [t]'s due date and time at the UTC instant [utc].
  static void setDue(Task t, DateTime utc) => _setDue(t, utc);

  static void _setDue(Task t, DateTime utc) {
    String two(int v) => v.toString().padLeft(2, '0');
    t.dueDate = '${utc.year.toString().padLeft(4, '0')}-${two(utc.month)}-${two(utc.day)}';
    t.dueTime = '${two(utc.hour)}:${two(utc.minute)}';
  }

  // ─── Reading a series ─────────────────────────────────────────────────

  /// The task's rule: [Task.rrule], or the one its legacy repeatType implies.
  static RRule? ruleOf(Task t) =>
      RRule.tryParse(t.rrule) ?? RRule.fromRepeatType(t.repeatType);

  static bool isRepeating(Task t) => ruleOf(t) != null && dueUtc(t) != null;

  static DateTime? dueUtc(Task t) => utcOf(t.dueDate, t.dueTime);

  /// First occurrence (UTC): [Task.seriesStart], else the due date.
  static DateTime? startUtc(Task t) =>
      parseIsoMinute(t.seriesStart) ?? dueUtc(t);

  /// Wall-clock occurrences of [t] from its start up to [to].
  static Iterable<DateTime> wallOccurrences(Task t, {DateTime? to}) {
    final rule = ruleOf(t);
    final start = startUtc(t);
    if (rule == null || start == null) return const [];
    final ex = t.exDates.toSet();
    return rule
        .occurrences(toWall(start), to: to)
        .where((d) => !ex.contains(dateKey(d)));
  }

  /// Whether the series has an occurrence on the local calendar [day].
  static bool occursOn(Task t, DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    for (final o in wallOccurrences(t, to: DateTime(d.year, d.month, d.day, 23, 59))) {
      final od = DateTime(o.year, o.month, o.day);
      if (od == d) return true;
    }
    return false;
  }

  static bool isDoneOn(Task t, DateTime day) =>
      t.doneDates.contains(dateKey(day));

  /// The first occurrence strictly after [afterWall] that is not done.
  static DateTime? nextPendingAfter(Task t, DateTime afterWall) {
    final done = t.doneDates.toSet();
    for (final o in wallOccurrences(t)) {
      if (!o.isAfter(afterWall)) continue;
      if (done.contains(dateKey(o))) continue;
      return o;
    }
    return null;
  }

  // ─── Changing a series ────────────────────────────────────────────────

  /// Marks the occurrence on [dayWall] done (default: the current due one).
  /// When that is the current due occurrence, the task rolls forward to the
  /// next pending occurrence that is today or later (missed ones stay in the
  /// history as missed). When the series has ended, the task is completed.
  /// Returns true if the due date moved (reminders need rescheduling).
  static bool completeOccurrence(Task t, {DateTime? dayWall, DateTime? nowUtc}) {
    final due = dueUtc(t);
    if (due == null || ruleOf(t) == null) return false;
    anchor(t);
    final dueWall = toWall(due);
    final target = dayWall ?? dueWall;
    final key = dateKey(target);
    if (!t.doneDates.contains(key)) t.doneDates.add(key);
    if (dateKey(dueWall) != key) return false;
    return _rollForward(t, from: dueWall, nowUtc: nowUtc);
  }

  /// Un-marks the occurrence on [dayWall]. If it is earlier than the current
  /// due occurrence, the task moves back to it.
  static void uncompleteOccurrence(Task t, DateTime dayWall) {
    final key = dateKey(dayWall);
    t.doneDates.remove(key);
    t.completed = false;
    t.completedAt = 'none';
    final due = dueUtc(t);
    for (final o in wallOccurrences(t)) {
      if (dateKey(o) != key) continue;
      if (due == null || toWall(due).isAfter(o)) _setDue(t, fromWall(o));
      return;
    }
  }

  /// Removes one occurrence from the series ("delete this occurrence").
  static bool skipOccurrence(Task t, {DateTime? dayWall, DateTime? nowUtc}) {
    final due = dueUtc(t);
    if (due == null || ruleOf(t) == null) return false;
    anchor(t);
    final dueWall = toWall(due);
    final target = dayWall ?? dueWall;
    final key = dateKey(target);
    if (!t.exDates.contains(key)) t.exDates.add(key);
    t.doneDates.remove(key);
    if (dateKey(dueWall) != key) return false;
    return _rollForward(t, from: dueWall, nowUtc: nowUtc);
  }

  /// Ends the series before [dayWall] ("delete this and following").
  static void endBefore(Task t, DateTime dayWall) {
    final rule = ruleOf(t);
    if (rule == null) return;
    anchor(t);
    final until = DateTime(dayWall.year, dayWall.month, dayWall.day - 1);
    t.rrule = rule.copyWith(until: until, clearEnd: false).toString();
    final start = startUtc(t);
    if (start != null && toWall(start).isAfter(until)) {
      // Nothing left before the cut: the whole series goes.
      t.completed = true;
      return;
    }
    if (dueUtc(t) != null && toWall(dueUtc(t)!).isAfter(until)) {
      t.completed = true;
      t.completedAt = DateTime.now().toUtc().toString();
    }
  }

  /// Makes [t] a series anchored at its current due date if it is not yet
  /// (tasks made before rules existed only had a repeatType).
  static void anchor(Task t) {
    final rule = ruleOf(t);
    if (rule == null) return;
    t.rrule ??= rule.toString();
    if (t.seriesStart == null) {
      final due = dueUtc(t);
      if (due != null) t.seriesStart = isoMinute(due);
    }
  }

  static bool _rollForward(Task t, {required DateTime from, DateTime? nowUtc}) {
    final todayWall = toWall(nowUtc ?? DateTime.now().toUtc());
    final startOfToday = DateTime(todayWall.year, todayWall.month, todayWall.day);
    // Next pending occurrence after the one just handled, but never in the
    // past: catching up on missed days one tap at a time helps nobody.
    var next = nextPendingAfter(t, from);
    while (next != null && next.isBefore(startOfToday)) {
      next = nextPendingAfter(t, next);
    }
    if (next == null) {
      t.completed = true;
      t.completedAt = DateTime.now().toUtc().toString();
      return false;
    }
    _setDue(t, fromWall(next));
    t.completed = false;
    t.completedAt = 'none';
    return true;
  }

  /// After the rule or anchor changed (edit, or a change from a calendar),
  /// points the due date at the first pending occurrence from today on,
  /// or the first pending one at all if the series is still in the future.
  static void recomputeDue(Task t, {DateTime? nowUtc}) {
    final todayWall = toWall(nowUtc ?? DateTime.now().toUtc());
    final startOfToday = DateTime(todayWall.year, todayWall.month, todayWall.day);
    final done = t.doneDates.toSet();
    DateTime? pick;
    for (final o in wallOccurrences(t)) {
      if (done.contains(dateKey(o))) continue;
      pick ??= o;
      if (!o.isBefore(startOfToday)) {
        pick = o;
        break;
      }
    }
    if (pick == null) {
      t.completed = true;
      return;
    }
    _setDue(t, fromWall(pick));
  }

  // ─── Presentation ─────────────────────────────────────────────────────

  /// Occurrences in the last 30 days (before today) that were neither done
  /// nor removed.
  static int missedCount(Task t, {DateTime? nowUtc}) {
    final todayWall = toWall(nowUtc ?? DateTime.now().toUtc());
    final startOfToday = DateTime(todayWall.year, todayWall.month, todayWall.day);
    final from = startOfToday.subtract(const Duration(days: 30));
    final done = t.doneDates.toSet();
    var n = 0;
    for (final o in wallOccurrences(t, to: startOfToday)) {
      if (o.isBefore(from)) continue;
      if (!o.isBefore(startOfToday)) break;
      if (!done.contains(dateKey(o))) n++;
    }
    return n;
  }

  /// At launch: an open series still pointing at a past day moves to its
  /// next pending occurrence from today on (the missed ones stay visible in
  /// its history). Returns true if the due date moved.
  static bool catchUp(Task t, {DateTime? nowUtc}) {
    if (t.completed || ruleOf(t) == null) return false;
    final due = dueUtc(t);
    if (due == null) return false;
    final todayWall = toWall(nowUtc ?? DateTime.now().toUtc());
    final startOfToday = DateTime(todayWall.year, todayWall.month, todayWall.day);
    if (!toWall(due).isBefore(startOfToday)) return false;
    anchor(t);
    final before = '${t.dueDate} ${t.dueTime}';
    final done = t.doneDates.toSet();
    for (final o in wallOccurrences(t)) {
      if (o.isBefore(startOfToday) || done.contains(dateKey(o))) continue;
      _setDue(t, fromWall(o));
      return before != '${t.dueDate} ${t.dueTime}';
    }
    t.completed = true; // the series has ended
    t.completedAt = DateTime.now().toUtc().toString();
    return false;
  }

  /// The repeatType to give the notification plugin: its native repeat
  /// only fits plain rules; anything else gets one reminder per occurrence,
  /// rescheduled each time the series rolls forward.
  static String reminderRepeatType(Task t) {
    final r = ruleOf(t);
    if (r == null) return 'none';
    final plain = r.interval == 1 &&
        r.byDay.isEmpty &&
        r.byMonthDay == null &&
        r.count == null &&
        r.until == null &&
        t.exDates.isEmpty &&
        r.freq != Freq.yearly;
    return plain ? r.repeatType : 'none';
  }

  /// Status of the last [n] occurrences up to and including today.
  static List<OccurrenceStatus> recent(Task t, {int n = 7, DateTime? nowUtc}) {
    final todayWall = toWall(nowUtc ?? DateTime.now().toUtc());
    final endOfToday = DateTime(todayWall.year, todayWall.month, todayWall.day, 23, 59);
    final startOfToday = DateTime(todayWall.year, todayWall.month, todayWall.day);
    final done = t.doneDates.toSet();
    final all = wallOccurrences(t, to: endOfToday).toList();
    final last = all.length > n ? all.sublist(all.length - n) : all;
    return [
      for (final o in last)
        done.contains(dateKey(o))
            ? OccurrenceStatus.done
            : (o.isBefore(startOfToday)
                ? OccurrenceStatus.missed
                : OccurrenceStatus.pending),
    ];
  }

  /// Consecutive done occurrences ending at the latest past/today one.
  static int streak(Task t, {DateTime? nowUtc}) {
    final r = recent(t, n: 400, nowUtc: nowUtc);
    var s = 0;
    for (final st in r.reversed) {
      if (st == OccurrenceStatus.pending) continue;
      if (st != OccurrenceStatus.done) break;
      s++;
    }
    return s;
  }

  /// The rule as text for the task card, in the app language ([l] defaults
  /// to [AppStrings.current]).
  static String describe(Task t, [AppLocalizations? l]) {
    final rule = ruleOf(t);
    final start = startUtc(t);
    if (rule == null || start == null) return '';
    return rule.describe(toWall(start), l);
  }
}
