import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/sync/merge.dart';
import 'package:to_do_app/sync/recurrence.dart';
import 'package:to_do_app/sync/repeat_series.dart';

/// One task's twin in one calendar: the "remote-tracking branch" of git.
/// [base] is the merge base, the field values both sides had after the
/// last successful sync.
class SyncLink {
  final String remote; // google | outlook | local
  final String taskId;
  String calendarId;
  String eventId;
  String? etag;
  Fields? base;
  String? baseAt;

  SyncLink({
    required this.remote,
    required this.taskId,
    required this.calendarId,
    required this.eventId,
    this.etag,
    this.base,
    this.baseAt,
  });

  String get key => keyOf(remote, taskId);
  static String keyOf(String remote, String taskId) => '$remote|$taskId';

  Map<String, dynamic> toMap() => {
    'remote': remote,
    'taskId': taskId,
    'calendarId': calendarId,
    'eventId': eventId,
    'etag': etag,
    'base': base,
    'baseAt': baseAt,
  };

  static SyncLink? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final m = raw.cast<dynamic, dynamic>();
    final remote = m['remote'] as String?;
    final taskId = m['taskId'] as String?;
    final eventId = m['eventId'] as String?;
    if (remote == null || taskId == null || eventId == null) return null;
    final base = m['base'];
    return SyncLink(
      remote: remote,
      taskId: taskId,
      calendarId: (m['calendarId'] as String?) ?? '',
      eventId: eventId,
      etag: m['etag'] as String?,
      base: base is Map ? base.map((k, v) => MapEntry(k.toString(), v)) : null,
      baseAt: m['baseAt'] as String?,
    );
  }
}

/// Which way a one-way calendar copies tasks.
enum OneWayDirection {
  /// App → calendar: every task is written to the calendar; changes made in
  /// the calendar are overwritten and never reach the app.
  up,

  /// Calendar → app: every event becomes a task; the app never writes to the
  /// calendar.
  down,
}

/// A calendar the user picked for one-way copying. This is separate from
/// two-way sync (the TodApp calendar): any other calendar of a provider
/// can be used, and several per provider.
class OneWayCalendar {
  final String remote; // google | outlook | local
  final String calendarId;
  final String name;
  final OneWayDirection direction;

  const OneWayCalendar({
    required this.remote,
    required this.calendarId,
    required this.name,
    required this.direction,
  });

  /// The `remote` of this calendar's [SyncLink]s, so they never mix with the
  /// two-way links (whose `remote` is the plain provider key).
  String get linkKey => '${direction.name}:$remote:$calendarId';

  /// The provider of a link key or error key ('up:google:x' → 'google').
  static String providerOf(String key) {
    final parts = key.split(':');
    return parts.length >= 3 ? parts[1] : key;
  }

  Map<String, dynamic> toMap() => {
    'remote': remote,
    'calendarId': calendarId,
    'name': name,
    'direction': direction.name,
  };

  static OneWayCalendar? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final remote = raw['remote'] as String?;
    final id = raw['calendarId'] as String?;
    final dir = OneWayDirection.values.where((d) => d.name == raw['direction']);
    if (remote == null || id == null || id.isEmpty || dir.isEmpty) return null;
    return OneWayCalendar(
      remote: remote,
      calendarId: id,
      name: (raw['name'] as String?) ?? id,
      direction: dir.first,
    );
  }
}

/// How one calendar's syncing went lately, for the Sync status screen.
/// [key] is a provider key ('google') or a one-way [OneWayCalendar.linkKey].
class SyncStatus {
  final String key;

  /// When a sync of this calendar last finished without an error (UTC).
  DateTime? lastOkAt;

  /// The latest error, cleared by the next successful sync.
  DateTime? lastErrorAt;

  /// A [SyncProblemKind] name ('offline', 'expiredSignIn'...), so the
  /// screen can offer the right fix.
  String? errorKind;
  String? errorDetail;

  SyncStatus(this.key, {this.lastOkAt, this.lastErrorAt, this.errorKind, this.errorDetail});

  bool get hasError => lastErrorAt != null;

  Map<String, dynamic> toMap() => {
    'lastOkAt': lastOkAt?.toIso8601String(),
    'lastErrorAt': lastErrorAt?.toIso8601String(),
    'errorKind': errorKind,
    'errorDetail': errorDetail,
  };

  static SyncStatus fromMap(String key, Object? raw) {
    final m = raw is Map ? raw : const {};
    DateTime? at(String k) => DateTime.tryParse((m[k] as String?) ?? '');
    return SyncStatus(
      key,
      lastOkAt: at('lastOkAt'),
      lastErrorAt: at('lastErrorAt'),
      errorKind: m['errorKind'] as String?,
      errorDetail: m['errorDetail'] as String?,
    );
  }
}

/// A conflict the merge settled on its own (both sides changed the same
/// field; the newer change won), kept so the user can check it.
class SyncConflict {
  final DateTime at;
  final String text;
  const SyncConflict(this.at, this.text);

  Map<String, dynamic> toMap() => {'at': at.toIso8601String(), 'text': text};

  static SyncConflict? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final at = DateTime.tryParse((raw['at'] as String?) ?? '');
    final text = raw['text'] as String?;
    if (at == null || text == null) return null;
    return SyncConflict(at, text);
  }
}

/// The text every adapter stores in an event to mark it as the app's:
/// `taskId@installId`. The install id says which copy of the app wrote
/// the event, so one phone never cleans up events another phone wrote.
/// Events written before install ids existed hold just `taskId`.
class EventMarker {
  /// This installation's id; set at startup. Empty in tests by default.
  static String installId = '';

  static String encode(String taskId) => installId.isEmpty ? taskId : '$taskId@$installId';

  static ({String? taskId, String? writer}) decode(String? raw) {
    if (raw == null || raw.isEmpty) return (taskId: null, writer: null);
    final at = raw.indexOf('@');
    if (at < 0) return (taskId: raw, writer: null);
    final writer = raw.substring(at + 1);
    return (taskId: raw.substring(0, at), writer: writer.isEmpty ? null : writer);
  }

  /// Whether this installation may clean up an event that [writer] wrote.
  /// Unknown writers (old events) count as ours, as before.
  static bool isMine(String? writer) =>
      writer == null || installId.isEmpty || writer == installId;
}

/// An event as a calendar adapter reports it, already in sync form.
class RemoteEvent {
  final String id;
  final String? etag;

  /// Sync fields this calendar can report (see [syncedFields]). A missing key
  /// means "unknown here".
  final Fields fields;

  /// The app task id stored inside the event, if the app created it.
  final String? todoAppId;

  /// The install id of the app copy that wrote [todoAppId], if known.
  final String? writerId;

  /// When the calendar last changed the event, if it says.
  final DateTime? updated;

  /// True when [fields]['start'] may be a later occurrence than the real
  /// series start (the Android calendar only lists occurrences in a window).
  final bool approximateStart;

  const RemoteEvent({
    required this.id,
    required this.fields,
    this.etag,
    this.todoAppId,
    this.writerId,
    this.updated,
    this.approximateStart = false,
  });
}

/// The event no longer exists in the calendar (HTTP 404/410).
class RemoteGoneException implements Exception {
  final String message;
  const RemoteGoneException([this.message = 'event not found']);
  @override
  String toString() => 'RemoteGoneException: $message';
}

/// The event changed since it was read (HTTP 412, a rejected push).
class RemoteConflictException implements Exception {
  const RemoteConflictException();
  @override
  String toString() => 'RemoteConflictException';
}

/// A calendar that can only list events inside a date window. An event
/// outside it is not "missing", just out of view.
abstract class WindowedRemote {
  bool covers(DateTime startUtc);
}

/// What every calendar adapter provides. The engine only talks to this.
/// A calendar that can list its events for importing them as tasks
/// (CalendarImport): each series once, with the occurrences that were
/// cancelled or moved as removed dates, and moved occurrences as one-off
/// events of their own. Only what is still ahead matters.
abstract class ImportableRemote {
  Future<void> prepare();

  Future<List<RemoteEvent>> listForImport(String calendarId, {DateTime? nowUtc});
}

abstract class CalendarRemote {
  /// 'google', 'outlook' or 'local' — the key used in db.syncToCalendars.
  String get key;

  /// Restores sign-in / permission. Throws if the calendar is unusable now.
  Future<void> prepare();

  /// Every event of the calendar (series masters, not their occurrences),
  /// following every page. Must be complete: an event missing from this
  /// list is treated as deleted.
  Future<List<RemoteEvent>> listAll(String calendarId);

  Future<RemoteEvent> create(String calendarId, Fields fields, String taskId);

  /// Writes [fields] over the event. [previous] is what the event held
  /// before (the merge base), so adapters can push only what changed
  /// (e.g. newly removed occurrences).
  Future<RemoteEvent> update(
    String calendarId,
    String eventId,
    Fields fields,
    String taskId, {
    Fields? previous,
    String? etag,
  });

  /// Deletes the event. Already gone counts as success.
  Future<void> delete(String calendarId, String eventId);
}

// ─── Task ⇄ sync fields ────────────────────────────────────────────────────

class TaskFields {
  /// The task's sync fields, in canonical form so equal values compare equal.
  static Fields of(Task t) {
    final rule = RepeatSeries.ruleOf(t);
    final start = rule != null ? RepeatSeries.startUtc(t) : RepeatSeries.dueUtc(t);
    return {
      'title': t.name.trim(),
      'notes': (t.note ?? '').trim(),
      'start': start == null ? null : RepeatSeries.isoMinute(start),
      'rrule': normalizedRule(rule, start),
      'exdates': rule == null ? '' : joinKeys(t.exDates),
      'completed': t.completed,
    };
  }

  /// Whether [t] belongs in the calendars at all.
  static bool isSyncable(Task t, {required bool hasLink, DateTime? nowUtc}) {
    final due = RepeatSeries.dueUtc(t);
    if (due == null) return false; // no date: nothing to put on a calendar
    if (t.name.trim().isEmpty) return false;
    if (hasLink) return true;
    if (RepeatSeries.ruleOf(t) != null && !t.completed) return true;
    // Don't flood the calendars with years of finished history.
    final cutoff = (nowUtc ?? DateTime.now().toUtc()).subtract(
      const Duration(days: 60),
    );
    return due.isAfter(cutoff);
  }

  /// Applies merged [f] to [t]. Returns true if the due date/time moved.
  static bool apply(Task t, Fields f) {
    final beforeDue = '${t.dueDate} ${t.dueTime}';
    t.name = (f['title'] as String?) ?? t.name;
    t.note = (f['notes'] as String?) ?? '';
    final wasCompleted = t.completed;
    t.completed = f['completed'] == true;
    if (t.completed != wasCompleted) {
      t.completedAt = t.completed ? DateTime.now().toUtc().toString() : 'none';
    }
    final rruleText = (f['rrule'] as String?) ?? '';
    final rule = RRule.tryParse(rruleText);
    final start = RepeatSeries.parseIsoMinute(f['start'] as String?);
    if (rule != null) {
      final oldAnchor = '${t.rrule}|${t.seriesStart}|${t.exDates.join(',')}';
      t.rrule = rule.toString();
      t.repeatType = rule.repeatType;
      if (start != null) t.seriesStart = RepeatSeries.isoMinute(start);
      t.exDates = splitKeys(f['exdates'] as String?).toList()..sort();
      final newAnchor = '${t.rrule}|${t.seriesStart}|${t.exDates.join(',')}';
      if (oldAnchor != newAnchor && !t.completed) RepeatSeries.recomputeDue(t);
    } else {
      t.rrule = null;
      t.seriesStart = null;
      t.exDates = [];
      t.repeatType = 'none';
      if (start != null) {
        String two(int v) => v.toString().padLeft(2, '0');
        t.dueDate = '${start.year}-${two(start.month)}-${two(start.day)}';
        t.dueTime = '${two(start.hour)}:${two(start.minute)}';
      }
    }
    return beforeDue != '${t.dueDate} ${t.dueTime}';
  }

  /// A new task for an event created directly in a calendar.
  static Task newTaskFrom(Fields f, {required String id, required String source}) {
    final t = Task(
      name: 'Untitled',
      id: id,
      dueDate: null,
      dueTime: null,
      category: 'None',
      priority: 'Medium',
      repeatType: 'none',
      reminderAmount: -1,
      reminderType: 'none',
      createdAt: DateTime.now().toUtc().toString(),
      source: source,
      completedAt: 'none',
    );
    // Seed the due date from the start so apply() can compute occurrences.
    final start = RepeatSeries.parseIsoMinute(f['start'] as String?);
    if (start != null) {
      String two(int v) => v.toString().padLeft(2, '0');
      t.dueDate = '${start.year}-${two(start.month)}-${two(start.day)}';
      t.dueTime = '${two(start.hour)}:${two(start.minute)}';
    }
    apply(t, f);
    return t;
  }
}

// ─── Shared helpers for adapters ───────────────────────────────────────────

/// Canonical rule text for a series starting at the UTC instant [start].
String normalizedRule(RRule? rule, DateTime? start) {
  if (rule == null) return '';
  if (start == null) return rule.toString();
  return rule.normalizedFor(RepeatSeries.toWall(start)).toString();
}

const _check = '✓ ';

/// Calendars have no "done" state: a finished task keeps its event with a
/// check mark in front of the title.
String titleForCalendar(Fields f) {
  final title = (f['title'] as String?) ?? '';
  return f['completed'] == true ? '$_check$title' : title;
}

/// Splits a calendar title back into (title, completed).
(String, bool) parseCalendarTitle(String? raw) {
  final s = (raw ?? '').trim();
  if (s.startsWith(_check.trim())) {
    return (s.substring(_check.trim().length).trim(), true);
  }
  return (s, false);
}
