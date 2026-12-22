import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/sync/merge.dart';
import 'package:to_do_app/sync/recurrence.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/sync/sync_engine.dart';
import 'package:to_do_app/sync/sync_models.dart';
import 'package:uuid/uuid.dart';

/// What one import did.
class ImportSummary {
  int created = 0;

  /// Already imported earlier (and that task still exists).
  int alreadyImported = 0;

  /// Over before today, or a series with no occurrence left.
  int past = 0;

  /// Events this app wrote (its own tasks in a calendar).
  int ownEvents = 0;

  final List<Task> tasks = [];
}

/// Copies calendar events into the task list ("Import events" on the
/// Google / Outlook / device calendar pages, and .ics files).
///
/// Every source hands over [RemoteEvent]s in the same shape two-way sync
/// uses: one per *series* (its real RRULE and removed dates), plus one-off
/// events for occurrences that were moved. They become tasks the same way
/// sync makes them ([TaskFields.newTaskFrom]), so a repeating event becomes
/// ONE repeating task, never a copy per occurrence.
///
/// Only what is still ahead is imported: one-off events from today on, and
/// series that still have an occurrence today or later. A series is
/// re-anchored at that occurrence (with COUNT reduced to what is left), so
/// years of past occurrences never show up as missed.
///
/// Imported events are remembered ([ToDoDataBase.importedEvents]): importing
/// again skips an event whose task still exists, and never overwrites edits.
class CalendarImport {
  static const _uuid = Uuid();

  /// How far ahead a series is searched for its next occurrence.
  static const _horizon = Duration(days: 366 * 5);

  static String keyOf(String source, String calendarId, String eventId) =>
      '$source|$calendarId|$eventId';

  /// [f] made ready to import, or null when nothing of it lies ahead.
  static Fields? forImport(Fields f, {DateTime? nowUtc}) {
    if (f['completed'] == true) return null;
    final start = RepeatSeries.parseIsoMinute(f['start'] as String?);
    if (start == null) return null;
    final nowWall = RepeatSeries.toWall(nowUtc ?? DateTime.now().toUtc());
    final todayWall = DateTime(nowWall.year, nowWall.month, nowWall.day);

    final rule = RRule.tryParse(f['rrule'] as String?);
    if (rule == null) {
      if (RepeatSeries.toWall(start).isBefore(todayWall)) return null;
      return {...f, 'rrule': '', 'exdates': ''};
    }

    // The first occurrence from today on that wasn't removed, and how many
    // the rule produced before it (COUNT counts those too).
    final ex = splitKeys(f['exdates'] as String?);
    final startWall = RepeatSeries.toWall(start);
    DateTime? next;
    var index = 0;
    for (final o in rule.occurrences(
      startWall,
      to: todayWall.add(_horizon),
      maxResults: 100000,
    )) {
      if (!o.isBefore(todayWall) && !ex.contains(dateKey(o))) {
        next = o;
        break;
      }
      index++;
    }
    if (next == null) return null;

    final rest = RRule(
      rule.freq,
      interval: rule.interval,
      byDay: _explicitDays(rule, startWall),
      byMonthDay: _explicitMonthDay(rule, startWall),
      count: rule.count == null ? null : rule.count! - index,
      until: rule.until,
    );
    final nextUtc = RepeatSeries.fromWall(next);
    final from = dateKey(next);
    return {
      ...f,
      'start': RepeatSeries.isoMinute(nextUtc),
      'rrule': normalizedRule(rest, nextUtc),
      'exdates': joinKeys(ex.where((k) => k.compareTo(from) > 0)),
    };
  }

  // A rule read with normalizedRule() leaves out what its start implied
  // (the start's weekday, the start's day of month). Moving the start must
  // not change those, so they are written out before the move.
  static List<ByDay> _explicitDays(RRule r, DateTime start) =>
      r.freq == Freq.weekly && r.byDay.isEmpty ? [ByDay(start.weekday)] : r.byDay;

  static int? _explicitMonthDay(RRule r, DateTime start) =>
      r.freq == Freq.monthly && r.byDay.isEmpty && r.byMonthDay == null
          ? start.day
          : r.byMonthDay;

  /// Adds the tasks for [events] of [calendarId] in [source] ('google',
  /// 'outlook', 'local' or 'ics'). [customize] adjusts each new task before
  /// it is saved (the .ics page's category, priority, reminder, star).
  static Future<ImportSummary> importEvents(
    ToDoDataBase db,
    List<RemoteEvent> events, {
    required String source,
    required String calendarId,
    void Function(Task task)? customize,
    DateTime? nowUtc,
  }) async {
    final summary = ImportSummary();
    final imported = db.importedEvents;
    final ids = {for (final t in db.toDoList) t.id};
    // Tasks the old importers made carry the event in localEventId.
    final legacy = {
      for (final t in db.toDoList)
        if (t.localEventId.isNotEmpty) '${t.localCalendarId}|${t.localEventId}',
    };

    for (final ev in events) {
      final key = keyOf(source, calendarId, ev.id);
      final known = imported[key];
      if ((known != null && ids.contains(known)) ||
          legacy.contains('$calendarId|${ev.id}')) {
        summary.alreadyImported++;
        continue;
      }
      if (ev.todoAppId != null) {
        summary.ownEvents++;
        continue;
      }
      final f = forImport(ev.fields, nowUtc: nowUtc);
      if (f == null) {
        summary.past++;
        continue;
      }
      final task = TaskFields.newTaskFrom(
        f,
        id: _uuid.v4(),
        source: source,
      );
      if (task.name.trim().isEmpty || task.name == 'Untitled') {
        task.name = AppStrings.current.syncUntitledEvent;
      }
      task.priority = 'Low';
      task.category = db.settings.defaultCategory;
      if (!db.categories.contains(task.category)) task.category = 'None';
      task.localCalendarId = calendarId;
      task.localEventId = ev.id;
      customize?.call(task);
      if (RepeatSeries.dueUtc(task) == null) {
        summary.past++;
        continue;
      }
      await db.appendTask(task);
      imported[key] = task.id;
      ids.add(task.id);
      summary.created++;
      summary.tasks.add(task);
    }

    if (summary.created > 0) {
      await db.saveImportedEvents(imported);
      // Two-way sync, if on, puts the new tasks in the TodApp calendar.
      SyncEngine.requestSoon();
    }
    return summary;
  }
}

/// "Import events" on a calendar page: imports each of [calendarIds] from
/// [remote] ('google', 'outlook' or 'local' as [source]). The TodApp calendar
/// is skipped: its events are the app's own tasks.
Future<ImportSummary> importFromCalendars(
  ToDoDataBase db,
  ImportableRemote remote, {
  required String source,
  required Iterable<String> calendarIds,
}) async {
  await remote.prepare();
  final total = ImportSummary();
  final syncCal = db.syncToCalendars[source];
  for (final id in calendarIds) {
    if (id == syncCal) continue;
    final s = await CalendarImport.importEvents(
      db,
      await remote.listForImport(id),
      source: source,
      calendarId: id,
    );
    total
      ..created += s.created
      ..alreadyImported += s.alreadyImported
      ..past += s.past
      ..ownEvents += s.ownEvents
      ..tasks.addAll(s.tasks);
  }
  return total;
}
