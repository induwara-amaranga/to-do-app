import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/sync/merge.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/sync/sync_models.dart';
import 'package:uuid/uuid.dart';

/// What one sync run did, per calendar.
class SyncReport {
  final Map<String, Object> errors = {};
  final List<String> conflicts = [];
  int created = 0, updated = 0, deleted = 0;
  int hubCreated = 0, hubUpdated = 0, hubDeleted = 0;
  int duplicatesRemoved = 0;

  bool get ok => errors.isEmpty;
  bool get changedHub => hubCreated + hubUpdated + hubDeleted > 0;

  @override
  String toString() =>
      'SyncReport(remote +$created ~$updated -$deleted, app +$hubCreated '
      '~$hubUpdated -$hubDeleted, dupes $duplicatesRemoved, '
      'conflicts ${conflicts.length}, errors ${errors.keys.toList()})';
}

/// Git-style sync between the app (the hub, the one source of truth) and
/// each calendar's ToDoList calendar (the remotes).
///
/// Every run, for each linked calendar: FETCH its complete event list, MERGE
/// each event with its task three ways (base / app / calendar, see
/// [mergeFields]), then PUSH what the calendar is missing. Calendars never
/// talk to each other: a change made in Outlook reaches Google by first
/// becoming a change to the task in the app. A run repeats (at most 3
/// rounds) while it keeps changing tasks, so one run brings every calendar
/// level with the app.
///
/// Nothing is queued separately: a task whose fields differ from its link's
/// base IS a pending change, so failures are simply retried by the next run
/// and one calendar being offline never blocks the others.
class SyncEngine {
  SyncEngine({required this.db, required this.remotes});

  static SyncEngine? _instance;
  static SyncEngine get instance {
    final i = _instance;
    if (i == null) throw StateError('SyncEngine.install() was not called');
    return i;
  }

  static bool get isInstalled => _instance != null;

  /// [requestSync] on the installed engine, if any (none in widget tests).
  static void requestSoon({Duration delay = const Duration(seconds: 2)}) =>
      _instance?.requestSync(delay: delay);

  /// [syncAll] on the installed engine, or an empty report if none.
  static Future<SyncReport> syncNow({Set<String>? only}) =>
      _instance?.syncAll(only: only) ?? Future.value(SyncReport());
  static void install(SyncEngine engine) => _instance = engine;

  @visibleForTesting
  static void uninstall() => _instance = null;

  final ToDoDataBase db;
  final Map<String, CalendarRemote> remotes;

  /// Called after a run changed tasks in the app, so screens refresh.
  VoidCallback? onHubChanged;

  /// Called when a run starts / finishes (for the progress indicator).
  VoidCallback? onStart;
  void Function(SyncReport report)? onFinish;

  /// Whether a failed calendar's error is saved for the Sync status screen.
  /// Background runs turn it off: a silent sign-in that only works with the
  /// app open is not an error the user needs to fix.
  bool recordErrors = true;

  /// Turns an error into (kind, detail) for [SyncStatus]; injected so the
  /// engine stays free of plugin code. Default: kind 'other'.
  ({String kind, String detail}) Function(String key, Object error)? classifyError;

  /// Checked between calendars; true ends the run early (the app opening
  /// while a background sync runs). What was done is kept.
  bool Function()? shouldStop;

  static const _uuid = Uuid();
  Future<SyncReport>? _running;
  bool _again = false;
  Timer? _debounce;

  /// Calendars that sync is switched on for.
  Iterable<String> get enabledRemotes => remotes.keys.where((k) {
    final cal = db.syncToCalendars[k];
    return cal != null && cal != 'none' && cal.toString().isNotEmpty;
  });

  /// One-way calendars whose provider has an adapter. A calendar that is
  /// also the provider's two-way ToDoList calendar is skipped: two-way wins.
  Iterable<OneWayCalendar> get activeOneWay => db.oneWayCalendars.where(
    (c) =>
        remotes.containsKey(c.remote) &&
        db.syncToCalendars[c.remote]?.toString() != c.calendarId,
  );

  /// Asks for a sync soon. Many quick edits collapse into one run.
  void requestSync({Duration delay = const Duration(seconds: 2)}) {
    if (enabledRemotes.isEmpty && activeOneWay.isEmpty) return;
    _debounce?.cancel();
    _debounce = Timer(delay, () => syncAll());
  }

  /// Runs a sync now (or joins the running one, then runs once more so the
  /// latest edits are included).
  Future<SyncReport> syncAll({Set<String>? only}) {
    if (_running != null) {
      _again = true;
      return _running!;
    }
    final run = _run(only).whenComplete(() {
      _running = null;
      if (_again) {
        _again = false;
        requestSync(delay: Duration.zero);
      }
    });
    _running = run;
    return run;
  }

  /// [only] holds two-way provider keys and/or one-way [OneWayCalendar.linkKey]s.
  Future<SyncReport> _run(Set<String>? only) async {
    final report = SyncReport();
    final targets = enabledRemotes.where((k) => only == null || only.contains(k)).toList();
    final oneWay =
        activeOneWay.where((c) => only == null || only.contains(c.linkKey)).toList();
    if (targets.isEmpty && oneWay.isEmpty) return report;
    onStart?.call();
    final failed = <String>{};
    final done = <String>{};
    bool stop() => shouldStop?.call() == true;
    Future<void> guarded(String key, Future<void> Function() job) async {
      if (stop()) return;
      try {
        await job();
        done.add(key);
      } catch (e) {
        report.errors[key] = e;
      }
    }

    try {
      // Calendar → app first, so what they bring in reaches every other
      // calendar in this same run.
      for (final c in oneWay.where((c) => c.direction == OneWayDirection.down)) {
        await guarded(c.linkKey, () => _mirrorDown(c, report));
      }
      for (var round = 0; round < 3 && targets.isNotEmpty; round++) {
        final before = report.hubCreated + report.hubUpdated + report.hubDeleted;
        for (final key in targets) {
          if (failed.contains(key) || stop()) continue;
          try {
            await _syncOne(remotes[key]!, db.syncToCalendars[key].toString(), report);
            done.add(key);
          } catch (e) {
            // One calendar failing (offline, signed out) must not stop the
            // others; its pending changes are retried next run.
            report.errors[key] = e;
            failed.add(key);
          }
        }
        final after = report.hubCreated + report.hubUpdated + report.hubDeleted;
        if (after == before) break; // nothing new to spread to the others
      }
      // App → calendar last, once the app holds everything.
      for (final c in oneWay.where((c) => c.direction == OneWayDirection.up)) {
        await guarded(c.linkKey, () => _mirrorUp(c, report));
      }
    } finally {
      try {
        _recordStatus(report, done);
      } catch (e) {
        // Only the status screen loses out; the sync itself is done.
        debugPrint('Could not save sync status: $e');
      }
      if (report.changedHub) onHubChanged?.call();
      onFinish?.call(report);
    }
    return report;
  }

  /// Saves what this run did per calendar, and its conflicts, for the Sync
  /// status screen.
  void _recordStatus(SyncReport report, Set<String> done) {
    final now = DateTime.now().toUtc();
    final statuses = db.syncStatuses;
    SyncStatus of(String key) => statuses.putIfAbsent(key, () => SyncStatus(key));
    for (final key in done) {
      if (report.errors.containsKey(key)) continue;
      of(key)
        ..lastOkAt = now
        ..lastErrorAt = null
        ..errorKind = null
        ..errorDetail = null;
    }
    if (recordErrors) {
      for (final e in report.errors.entries) {
        final c = classifyError?.call(e.key, e.value) ?? (kind: 'other', detail: '${e.value}');
        of(e.key)
          ..lastErrorAt = now
          ..errorKind = c.kind
          ..errorDetail = c.detail;
      }
    }
    db.saveSyncStatuses(statuses);
    db.addSyncConflicts([for (final c in report.conflicts) SyncConflict(now, c)]);
  }

  // ─── One calendar ─────────────────────────────────────────────────────

  Future<void> _syncOne(CalendarRemote remote, String calendarId, SyncReport report) async {
    await remote.prepare();

    // Links to a different calendar (the user picked another one) are stale.
    for (final l in db.linksFor(remote.key).toList()) {
      if (l.calendarId != calendarId) await db.removeLink(l);
    }

    // 1. FETCH ─────────────────────────────────────────────────────────
    final events = await remote.listAll(calendarId);
    final byId = {for (final e in events) e.id: e};
    final byTaskId = <String, RemoteEvent>{};
    for (final e in events) {
      if (e.todoAppId != null) byTaskId.putIfAbsent(e.todoAppId!, () => e);
    }
    final handled = <String>{};

    Task? taskById(String id) {
      for (final t in db.toDoList) {
        if (t.id == id) return t;
      }
      return null;
    }

    // 2. MERGE every linked pair ──────────────────────────────────────
    for (final link in db.linksFor(remote.key).toList()) {
      final task = taskById(link.taskId);
      var ev = byId[link.eventId];
      if (ev == null) {
        final byMarker = byTaskId[link.taskId];
        if (byMarker != null && !handled.contains(byMarker.id)) ev = byMarker;
      }
      if (ev != null) handled.add(ev.id);

      // Deleted in the app (and the Undo window has closed).
      if (task == null) {
        if (db.pendingDeleteIds.contains(link.taskId)) continue;
        if (ev != null) {
          await remote.delete(calendarId, ev.id);
          report.deleted++;
        }
        await db.removeLink(link);
        continue;
      }
      if (!TaskFields.isSyncable(task, hasLink: true)) {
        if (ev != null) {
          await remote.delete(calendarId, ev.id);
          report.deleted++;
        }
        await db.removeLink(link);
        continue;
      }

      RepeatSeries.anchor(task);
      final local = TaskFields.of(task);

      // Out of the calendar's view (not deleted): leave the pair alone.
      // A series counts as in view when any occurrence could be.
      if (ev == null && remote is WindowedRemote && local['rrule'] == '') {
        final s = RepeatSeries.parseIsoMinute(
          (link.base?['start'] ?? local['start']) as String?,
        );
        if (s != null && !(remote as WindowedRemote).covers(s)) continue;
      }

      // Deleted in the calendar.
      if (ev == null) {
        if (link.base != null && fieldsEqual(local, link.base)) {
          await _deleteTask(task, from: _sourceOf(remote.key));
          await db.removeLink(link);
          report.hubDeleted++;
        } else {
          // Edited in the app since: the edit wins, put it back.
          await _push(remote, calendarId, task, local, report, link: link, recreate: true);
        }
        continue;
      }

      await _mergePair(remote, calendarId, task, link, ev, report);
    }

    // 3. Events with no link: created in the calendar, matched by marker
    //    after a reinstall, or duplicates left by older versions.
    final linkedTaskIds = {for (final l in db.linksFor(remote.key)) l.taskId};
    for (final ev in events) {
      if (handled.contains(ev.id)) continue;
      handled.add(ev.id);
      final marker = ev.todoAppId;
      if (marker != null) {
        final task = taskById(marker);
        if (task != null) {
          if (linkedTaskIds.contains(task.id)) {
            await remote.delete(calendarId, ev.id); // second copy of a task
            report.duplicatesRemoved++;
            continue;
          }
          final link = SyncLink(
            remote: remote.key,
            taskId: task.id,
            calendarId: calendarId,
            eventId: ev.id,
            etag: ev.etag,
          );
          await db.saveLink(link);
          linkedTaskIds.add(task.id);
          await _mergePair(remote, calendarId, task, link, ev, report);
          continue;
        }
        if (db.pendingDeleteIds.contains(marker)) continue;
        // A task this app made but no longer has: restored on a new install
        // or made on another device. Bring it back rather than delete it.
        await _adopt(remote, calendarId, ev, report, id: marker);
        linkedTaskIds.add(marker);
        continue;
      }

      // No marker: compare with unlinked tasks (same title and start).
      final f = ev.fields;
      Task? match;
      for (final t in db.toDoList) {
        if (linkedTaskIds.contains(t.id)) continue;
        final tf = TaskFields.of(t);
        if (tf['title'] == f['title'] && tf['start'] == f['start']) {
          match = t;
          break;
        }
      }
      if (match != null) {
        final link = SyncLink(
          remote: remote.key,
          taskId: match.id,
          calendarId: calendarId,
          eventId: ev.id,
          etag: ev.etag,
        );
        await db.saveLink(link);
        linkedTaskIds.add(match.id);
        await _mergePair(remote, calendarId, match, link, ev, report);
        continue;
      }
      // An exact copy of a task that already has its event: a duplicate
      // created by an older version of the app.
      final isDuplicate = db.linksFor(remote.key).any((l) {
        final t = taskById(l.taskId);
        if (t == null) return false;
        final tf = TaskFields.of(t);
        return tf['title'] == f['title'] &&
            tf['start'] == f['start'] &&
            tf['rrule'] == (f['rrule'] ?? tf['rrule']);
      });
      if (isDuplicate) {
        await remote.delete(calendarId, ev.id);
        report.duplicatesRemoved++;
        continue;
      }
      if (!_worthAdopting(f)) continue;
      final id = _uuid.v4();
      await _adopt(remote, calendarId, ev, report, id: id);
      linkedTaskIds.add(id);
    }

    // 4. PUSH tasks this calendar doesn't have yet ─────────────────────
    final origins = _downOrigins();
    for (final task in List<Task>.of(db.toDoList)) {
      if (linkedTaskIds.contains(task.id)) continue;
      if (!TaskFields.isSyncable(task, hasLink: false)) continue;
      // Copied from another calendar of this provider: it already shows there.
      if (origins[task.id] == remote.key) continue;
      RepeatSeries.anchor(task);
      await _push(remote, calendarId, task, TaskFields.of(task), report);
      linkedTaskIds.add(task.id);
    }
  }

  /// Three-way merge of one task and its event, then write whichever side
  /// is behind and move the base forward.
  Future<void> _mergePair(
    CalendarRemote remote,
    String calendarId,
    Task task,
    SyncLink link,
    RemoteEvent ev,
    SyncReport report,
  ) async {
    RepeatSeries.anchor(task);
    final local = TaskFields.of(task);
    final remoteFields = _remoteView(ev, link);

    final m = mergeFields(
      base: link.base,
      local: local,
      remote: remoteFields,
      localAt: DateTime.tryParse(task.updatedAt ?? ''),
      remoteAt: ev.updated,
    );
    if (m.conflicts.isNotEmpty) {
      report.conflicts.add('${task.name}: ${m.conflicts.join(', ')}');
    }

    if (!fieldsEqual(m.merged, local)) {
      final dueMoved = TaskFields.apply(task, m.merged);
      if (dueMoved) await _dropReminders(task);
      final i = db.toDoList.indexOf(task);
      if (i >= 0) await db.saveTaskAt(i);
      report.hubUpdated++;
    }

    if (remoteNeedsUpdate(m.merged, remoteFields, link.base)) {
      await _push(remote, calendarId, task, m.merged, report, link: link, etag: ev.etag);
    } else {
      link.base = m.merged;
      link.baseAt = DateTime.now().toUtc().toIso8601String();
      link.etag = ev.etag;
      await db.saveLink(link);
    }
  }

  /// [ev]'s fields, with one correction: the Android calendar can only show
  /// occurrences inside a window, so a long-running series looks like it
  /// starts later than it does. If that "start" is just a later occurrence
  /// of the same series, it is unchanged.
  Fields _remoteView(RemoteEvent ev, SyncLink link) {
    final remoteFields = Map<String, Object?>.of(ev.fields);
    if (ev.approximateStart && link.base != null) {
      final bs = RepeatSeries.parseIsoMinute(link.base!['start'] as String?);
      final rs = RepeatSeries.parseIsoMinute(remoteFields['start'] as String?);
      if (bs != null &&
          rs != null &&
          !rs.isBefore(bs) &&
          bs.hour == rs.hour &&
          bs.minute == rs.minute &&
          remoteFields['rrule'] == link.base!['rrule']) {
        remoteFields['start'] = link.base!['start'];
      }
    }
    return remoteFields;
  }

  /// Creates or updates the event for [task] and records the new base in
  /// the same step, so a crash can never leave an event without its link.
  /// [linkKey] is the link's `remote` when it is not the provider key (a
  /// one-way calendar).
  Future<void> _push(
    CalendarRemote remote,
    String calendarId,
    Task task,
    Fields fields,
    SyncReport report, {
    SyncLink? link,
    String? etag,
    bool recreate = false,
    String? linkKey,
  }) async {
    RemoteEvent written;
    if (link == null || recreate) {
      written = await remote.create(calendarId, fields, task.id);
      report.created++;
    } else {
      try {
        written = await remote.update(
          calendarId,
          link.eventId,
          fields,
          task.id,
          previous: link.base,
          etag: etag,
        );
        report.updated++;
      } on RemoteGoneException {
        written = await remote.create(calendarId, fields, task.id);
        report.created++;
      } on RemoteConflictException {
        // The event changed after we read it: leave the base alone so the
        // next run fetches and merges again.
        return;
      }
    }
    final l = link ??
        SyncLink(
          remote: linkKey ?? remote.key,
          taskId: task.id,
          calendarId: calendarId,
          eventId: written.id,
        );
    l.eventId = written.id;
    l.calendarId = calendarId;
    l.etag = written.etag;
    l.base = Map.of(fields);
    l.baseAt = DateTime.now().toUtc().toIso8601String();
    await db.saveLink(l);
  }

  Task? _taskById(String id) {
    for (final t in db.toDoList) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Task id → provider, for tasks copied in from a one-way (down) calendar.
  Map<String, String> _downOrigins() => {
    for (final l in db.links.values)
      if (l.remote.startsWith('${OneWayDirection.down.name}:'))
        l.taskId: OneWayCalendar.providerOf(l.remote),
  };

  // ─── One-way calendars ────────────────────────────────────────────────

  /// App → calendar. The calendar ends up holding one event per task, equal
  /// to the task; edits made there are overwritten and deleted events are
  /// put back. Only events this app wrote (linked, or carrying its task-id
  /// marker) are ever changed: the user's own events are left alone, and so
  /// are events another installation wrote (see [EventMarker]).
  Future<void> _mirrorUp(OneWayCalendar c, SyncReport report) async {
    final remote = remotes[c.remote]!;
    final calId = c.calendarId;
    final key = c.linkKey;
    await remote.prepare();

    final events = await remote.listAll(calId);
    final byId = {for (final e in events) e.id: e};
    final byTaskId = <String, RemoteEvent>{};
    for (final e in events) {
      if (e.todoAppId != null) byTaskId.putIfAbsent(e.todoAppId!, () => e);
    }
    final origins = _downOrigins();
    bool wanted(Task t, {required bool hasLink}) =>
        TaskFields.isSyncable(t, hasLink: hasLink) && origins[t.id] != c.remote;
    final handled = <String>{};

    // Every task already copied there.
    for (final link in db.linksFor(key).toList()) {
      final task = _taskById(link.taskId);
      var ev = byId[link.eventId];
      if (ev == null) {
        final byMarker = byTaskId[link.taskId];
        if (byMarker != null && !handled.contains(byMarker.id)) ev = byMarker;
      }
      if (ev != null) handled.add(ev.id);

      if (task == null && db.pendingDeleteIds.contains(link.taskId)) continue;
      if (task == null || !wanted(task, hasLink: true)) {
        if (ev != null) {
          await remote.delete(calId, ev.id);
          report.deleted++;
        }
        await db.removeLink(link);
        continue;
      }
      RepeatSeries.anchor(task);
      final local = TaskFields.of(task);
      if (ev == null) {
        if (remote is WindowedRemote && local['rrule'] == '') {
          final s = RepeatSeries.parseIsoMinute(local['start'] as String?);
          if (s != null && !(remote as WindowedRemote).covers(s)) continue;
        }
        await _push(remote, calId, task, local, report,
            link: link, recreate: true, linkKey: key);
        continue;
      }
      if (remoteNeedsUpdate(local, _remoteView(ev, link), link.base)) {
        await _push(remote, calId, task, local, report,
            link: link, etag: ev.etag, linkKey: key);
      }
    }

    // Events this app wrote that have no link (links lost on a reinstall,
    // or extra copies).
    final linked = {for (final l in db.linksFor(key)) l.taskId};
    for (final ev in events) {
      if (handled.contains(ev.id)) continue;
      final marker = ev.todoAppId;
      if (marker == null) continue; // the user's own event: never touched
      if (db.pendingDeleteIds.contains(marker)) continue;
      final task = _taskById(marker);
      if (task != null && !linked.contains(task.id) && wanted(task, hasLink: true)) {
        final link = SyncLink(
          remote: key,
          taskId: task.id,
          calendarId: calId,
          eventId: ev.id,
          etag: ev.etag,
        );
        await db.saveLink(link);
        linked.add(task.id);
        RepeatSeries.anchor(task);
        final local = TaskFields.of(task);
        if (remoteNeedsUpdate(local, ev.fields, null)) {
          await _push(remote, calId, task, local, report,
              link: link, etag: ev.etag, linkKey: key);
        } else {
          link.base = local;
          link.baseAt = DateTime.now().toUtc().toIso8601String();
          await db.saveLink(link);
        }
        continue;
      }
      // Written by the app on another phone that copies into this same
      // calendar: that phone looks after it.
      if (!EventMarker.isMine(ev.writerId)) continue;
      // A second copy, or a task the app no longer has.
      await remote.delete(calId, ev.id);
      if (task != null && linked.contains(task.id)) {
        report.duplicatesRemoved++;
      } else {
        report.deleted++;
      }
    }

    // Tasks not copied yet.
    for (final task in List<Task>.of(db.toDoList)) {
      if (linked.contains(task.id)) continue;
      if (!wanted(task, hasLink: false)) continue;
      RepeatSeries.anchor(task);
      await _push(remote, calId, task, TaskFields.of(task), report, linkKey: key);
      linked.add(task.id);
    }
  }

  /// Calendar → app. Every event becomes a task; a change made in the
  /// calendar updates the task (fields edited in the app since are kept
  /// unless the calendar changed them too); an event deleted there deletes
  /// its task if the app hadn't changed it. Nothing is ever written to the
  /// calendar. A task deleted in the app stays deleted: its link is kept so
  /// the event is not brought back.
  Future<void> _mirrorDown(OneWayCalendar c, SyncReport report) async {
    final remote = remotes[c.remote]!;
    final key = c.linkKey;
    await remote.prepare();

    final events = await remote.listAll(c.calendarId);
    final byId = {for (final e in events) e.id: e};
    final handled = <String>{};

    for (final link in db.linksFor(key).toList()) {
      final ev = byId[link.eventId];
      final task = _taskById(link.taskId);
      if (ev != null) handled.add(ev.id);

      if (ev == null) {
        final base = link.base;
        if (remote is WindowedRemote && (base?['rrule'] ?? '') == '') {
          final s = RepeatSeries.parseIsoMinute(base?['start'] as String?);
          if (s != null && !(remote as WindowedRemote).covers(s)) continue;
        }
        if (task != null) {
          RepeatSeries.anchor(task);
          if (base != null && fieldsEqual(TaskFields.of(task), base)) {
            await _deleteTask(task, from: _sourceOf(c.remote));
            report.hubDeleted++;
          }
          // Changed in the app since: kept, as an ordinary task.
        }
        await db.removeLink(link);
        continue;
      }
      if (task == null) continue; // deleted in the app: stays deleted

      final remoteFields = _remoteView(ev, link);
      RepeatSeries.anchor(task);
      final local = TaskFields.of(task);
      final merged = Map<String, Object?>.of(local);
      for (final k in syncedFields) {
        if (!remoteFields.containsKey(k)) continue;
        if (link.base == null || remoteFields[k] != link.base![k]) {
          merged[k] = remoteFields[k];
        }
      }
      if (!fieldsEqual(merged, local)) {
        if (TaskFields.apply(task, merged)) await _dropReminders(task);
        final i = db.toDoList.indexOf(task);
        if (i >= 0) await db.saveTaskAt(i);
        report.hubUpdated++;
      }
      link.base = {...?link.base, ...remoteFields};
      link.baseAt = DateTime.now().toUtc().toIso8601String();
      link.etag = ev.etag;
      await db.saveLink(link);
    }

    // New events.
    final linked = {for (final l in db.linksFor(key)) l.taskId};
    for (final ev in events) {
      if (handled.contains(ev.id)) continue;
      final f = ev.fields;

      // Already a task: written by this app, or the same title and time.
      Task? match;
      final marker = ev.todoAppId;
      if (marker != null) {
        if (db.pendingDeleteIds.contains(marker)) continue;
        match = _taskById(marker);
      }
      if (match == null) {
        for (final t in db.toDoList) {
          if (linked.contains(t.id)) continue;
          final tf = TaskFields.of(t);
          if (tf['title'] == f['title'] && tf['start'] == f['start']) {
            match = t;
            break;
          }
        }
      }
      if (match != null && linked.contains(match.id)) continue;

      String taskId;
      if (match != null) {
        taskId = match.id;
      } else {
        if (!_worthAdopting(f)) continue;
        final task = TaskFields.newTaskFrom(f, id: _uuid.v4(), source: _sourceOf(c.remote));
        if (RepeatSeries.dueUtc(task) == null) continue;
        await db.appendTask(task);
        report.hubCreated++;
        taskId = task.id;
      }
      await db.saveLink(SyncLink(
        remote: key,
        taskId: taskId,
        calendarId: c.calendarId,
        eventId: ev.id,
        etag: ev.etag,
        base: Map.of(f),
        baseAt: DateTime.now().toUtc().toIso8601String(),
      ));
      linked.add(taskId);
    }
  }

  /// Makes a task for an event that was created in the calendar.
  Future<void> _adopt(
    CalendarRemote remote,
    String calendarId,
    RemoteEvent ev,
    SyncReport report, {
    required String id,
  }) async {
    final task = TaskFields.newTaskFrom(ev.fields, id: id, source: _sourceOf(remote.key));
    if (RepeatSeries.dueUtc(task) == null) return;
    await db.appendTask(task);
    report.hubCreated++;
    final link = SyncLink(
      remote: remote.key,
      taskId: id,
      calendarId: calendarId,
      eventId: ev.id,
      etag: ev.etag,
      base: TaskFields.of(task),
      baseAt: DateTime.now().toUtc().toIso8601String(),
    );
    // Events made elsewhere carry no marker yet: write it so a reinstall can
    // match them. Their content is unchanged.
    if (ev.todoAppId != id) {
      try {
        final w = await remote.update(calendarId, ev.id, TaskFields.of(task), id,
            previous: TaskFields.of(task), etag: ev.etag);
        link.etag = w.etag;
      } catch (_) {
        // Not fatal: the event is linked by id either way.
      }
    }
    await db.saveLink(link);
  }

  bool _worthAdopting(Fields f) {
    final start = RepeatSeries.parseIsoMinute(f['start'] as String?);
    if (start == null) return false;
    if ((f['rrule'] as String?)?.isNotEmpty == true) return true;
    return start.isAfter(DateTime.now().toUtc().subtract(const Duration(days: 60)));
  }

  /// A calendar deleted the task: it goes to Recently deleted, so a delete
  /// made in a calendar (perhaps by mistake) can be undone in the app.
  Future<void> _deleteTask(Task task, {required String from}) async {
    final ids = List<int>.of(task.notificationIds);
    task.notificationIds = [];
    if (ids.isNotEmpty) await cancelNotifications?.call(ids);
    try {
      await db.addToBin([task], from: from);
    } catch (e) {
      debugPrint('Could not keep ${task.id} in Recently deleted: $e');
    }
    await db.removeTasks([task]);
  }

  /// Reminders scheduled for the old time are wrong after a calendar moved
  /// the task. They are cancelled and the task is queued in
  /// [ToDoDataBase.remindersToReschedule]; the app schedules them again for
  /// the new time after the run (or on its next resume).
  Future<void> _dropReminders(Task task) async {
    final ids = List<int>.of(task.notificationIds);
    task.notificationIds = [];
    if (ids.isNotEmpty) await cancelNotifications?.call(ids);
    if (_hasReminder(task)) {
      try {
        db.addReminderToReschedule(task.id);
      } catch (e) {
        debugPrint('Could not queue reminders of ${task.id}: $e');
      }
    }
  }

  static bool _hasReminder(Task t) =>
      t.reminderAmount >= 0 && t.reminderType != null && t.reminderType != 'none';

  /// Injected so the engine stays free of plugin code (and testable).
  Future<void> Function(List<int> ids)? cancelNotifications;

  static String _sourceOf(String remote) => switch (remote) {
    'google' => 'google',
    'outlook' => 'outlook',
    _ => 'local calendar',
  };
}
