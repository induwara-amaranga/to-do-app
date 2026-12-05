import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/sync/merge.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/sync/sync_engine.dart';
import 'package:to_do_app/sync/sync_models.dart';

import '../helpers/test_data.dart';

/// A calendar that only sees ±30 days, like the Android adapter's window.
class WindowedFake extends FakeRemote implements WindowedRemote {
  WindowedFake(super.key);
  @override
  bool covers(DateTime startUtc) =>
      startUtc.difference(DateTime.now().toUtc()).inDays.abs() < 30;
  @override
  Future<List<RemoteEvent>> listAll(String calendarId) async =>
      (await super.listAll(calendarId))
          .where((e) => covers(RepeatSeries.parseIsoMinute(e.fields['start'] as String?)!))
          .toList();
}

/// An in-memory calendar with the same contract as the real adapters.
class FakeRemote implements CalendarRemote {
  FakeRemote(this.key, {this.reportsExdates = true, this.keepsMarker = true});

  @override
  final String key;
  final bool reportsExdates;
  final bool keepsMarker;
  final Map<String, Map<String, Object?>> events = {};
  final Map<String, String?> markers = {};
  final Map<String, String?> writers = {}; // install id of the writing app
  final Map<String, DateTime> updatedAt = {};
  bool offline = false;
  int _seq = 0;
  int writes = 0;

  @override
  Future<void> prepare() async {
    if (offline) throw StateError('$key offline');
  }

  @override
  Future<List<RemoteEvent>> listAll(String calendarId) async {
    if (offline) throw StateError('$key offline');
    return [
      for (final e in events.entries)
        RemoteEvent(
          id: e.key,
          fields: reportsExdates ? Map.of(e.value) : (Map.of(e.value)..remove('exdates')),
          todoAppId: markers[e.key],
          writerId: writers[e.key],
          updated: updatedAt[e.key],
        ),
    ];
  }

  @override
  Future<RemoteEvent> create(String calendarId, Fields fields, String taskId) async {
    if (offline) throw StateError('$key offline');
    writes++;
    final id = '$key-${_seq++}';
    events[id] = Map.of(fields);
    markers[id] = keepsMarker ? taskId : null;
    writers[id] = EventMarker.installId.isEmpty ? null : EventMarker.installId;
    return RemoteEvent(id: id, fields: fields, todoAppId: taskId);
  }

  @override
  Future<RemoteEvent> update(String calendarId, String eventId, Fields fields, String taskId,
      {Fields? previous, String? etag}) async {
    if (offline) throw StateError('$key offline');
    if (!events.containsKey(eventId)) throw const RemoteGoneException();
    writes++;
    events[eventId] = Map.of(fields);
    if (keepsMarker) markers[eventId] = taskId;
    writers[eventId] = EventMarker.installId.isEmpty ? null : EventMarker.installId;
    return RemoteEvent(id: eventId, fields: fields, todoAppId: taskId);
  }

  @override
  Future<void> delete(String calendarId, String eventId) async {
    if (offline) throw StateError('$key offline');
    events.remove(eventId);
    markers.remove(eventId);
  }

  /// A user edit made directly in this calendar.
  void userEdit(String id, Map<String, Object?> changes) {
    events[id]!.addAll(changes);
    updatedAt[id] = DateTime.now().toUtc().add(const Duration(minutes: 1));
  }

  String idForTitle(String title) =>
      events.entries.firstWhere((e) => e.value['title'] == title).key;
}

void main() {
  late TestDb tdb;
  late SyncEngine engine;
  late FakeRemote google, outlook, local;

  setUpAll(() => initTestTimeZone());

  setUp(() async {
    tdb = await TestDb.open();
    google = FakeRemote('google');
    outlook = FakeRemote('outlook', reportsExdates: false);
    local = FakeRemote('local', reportsExdates: false);
    tdb.db.syncToCalendars = {'google': 'g-cal', 'outlook': 'o-cal', 'local': 'l-cal'};
    engine = SyncEngine(
      db: tdb.db,
      remotes: {'google': google, 'outlook': outlook, 'local': local},
    );
  });

  tearDown(() => tdb.dispose());

  Future<Task> addTask(String name, {String? date, String time = '10:00', String? rrule}) async {
    final t = makeTask(name, dueDate: date ?? utcDay(3), dueTime: time, id: 'task-$name');
    if (rrule != null) {
      t.rrule = rrule;
      t.repeatType = 'daily';
    }
    await tdb.db.appendTask(t);
    return t;
  }

  /// The invariant the whole design exists for: every calendar holds exactly
  /// one event per syncable task, with the same fields as the app.
  void expectAllInSync() {
    final tasks = tdb.db.toDoList.where((t) => TaskFields.isSyncable(t, hasLink: true)).toList();
    for (final r in [google, outlook, local]) {
      expect(r.events.length, tasks.length, reason: '${r.key} event count');
      for (final t in tasks) {
        final link = tdb.db.linkOf(r.key, t.id);
        expect(link, isNotNull, reason: '${r.key} link for ${t.name}');
        final ev = r.events[link!.eventId];
        expect(ev, isNotNull, reason: '${r.key} event for ${t.name}');
        final tf = TaskFields.of(t);
        for (final k in syncedFields) {
          if (!r.reportsExdates && k == 'exdates') continue;
          expect(ev![k], tf[k], reason: '${r.key}.${t.name}.$k');
        }
      }
    }
    final ids = tdb.db.toDoList.map((t) => t.id).toList();
    expect(ids.toSet().length, ids.length, reason: 'no duplicate tasks');
  }

  test('new tasks reach every calendar exactly once', () async {
    await addTask('Buy milk');
    await addTask('Gym', rrule: 'FREQ=WEEKLY;BYDAY=MO,WE');
    final r = await engine.syncAll();
    expect(r.ok, isTrue);
    expectAllInSync();
    await engine.syncAll(); // a second run changes nothing
    expect(google.writes + outlook.writes + local.writes, 6);
    expectAllInSync();
  });

  test('an edit in Outlook reaches the app, Google and Android', () async {
    await addTask('Report');
    await engine.syncAll();
    outlook.userEdit(outlook.idForTitle('Report'), {'title': 'Final report'});
    final r = await engine.syncAll();
    expect(r.hubUpdated, 1);
    expect(tdb.db.toDoList.single.name, 'Final report');
    expectAllInSync();
  });

  test('one calendar offline does not block the others, and catches up', () async {
    google.offline = true;
    await addTask('Call mum');
    final r = await engine.syncAll();
    expect(r.errors.keys, ['google']);
    expect(outlook.events.length, 1);
    expect(local.events.length, 1);
    google.offline = false;
    await engine.syncAll();
    expectAllInSync();
  });

  test('deleting in the app deletes everywhere, but not during Undo', () async {
    final t = await addTask('Temp');
    await engine.syncAll();
    tdb.db.pendingDeleteIds.add(t.id);
    await tdb.db.removeTasks([t]);
    await engine.syncAll();
    expect(google.events.length, 1, reason: 'undo window still open');
    tdb.db.pendingDeleteIds.remove(t.id);
    await engine.syncAll();
    expect(google.events, isEmpty);
    expect(outlook.events, isEmpty);
    expect(local.events, isEmpty);
  });

  test('deleting in a calendar deletes the task and its other events', () async {
    await addTask('Dentist');
    await engine.syncAll();
    local.events.clear();
    final r = await engine.syncAll();
    expect(r.hubDeleted, 1);
    expect(tdb.db.toDoList, isEmpty);
    expect(google.events, isEmpty);
    expect(outlook.events, isEmpty);
  });

  test('an event created in a calendar becomes a task everywhere', () async {
    google.events['g-x'] = {
      'title': 'Made on PC',
      'notes': '',
      'start': RepeatSeries.isoMinute(DateTime.now().toUtc().add(const Duration(days: 2))),
      'rrule': '',
      'exdates': '',
      'completed': false,
    };
    final r = await engine.syncAll();
    expect(r.hubCreated, 1);
    expect(tdb.db.toDoList.single.name, 'Made on PC');
    expectAllInSync();
  });

  test('reinstall: events are matched by their stored task id, not re-inserted', () async {
    await addTask('Keep me');
    await engine.syncAll();
    await tdb.db.removeLinksFor('google'); // links lost, events still there
    await tdb.db.removeLinksFor('outlook');
    final r = await engine.syncAll();
    expect(r.created, 0);
    expect(google.events.length, 1);
    expectAllInSync();
  });

  test('duplicates left by older versions are removed', () async {
    final t = await addTask('Dup');
    await engine.syncAll();
    // An old version inserted the same event twice (no marker on the copy).
    google.events['old-copy'] = Map.of(TaskFields.of(t));
    final r = await engine.syncAll();
    expect(r.duplicatesRemoved, 1);
    expectAllInSync();
  });

  test('skipping an occurrence reaches the calendars', () async {
    final t = await addTask('Standup', rrule: 'FREQ=DAILY');
    await engine.syncAll();
    RepeatSeries.skipOccurrence(t);
    await tdb.db.saveTaskAt(0);
    await engine.syncAll();
    final gEv = google.events[tdb.db.linkOf('google', t.id)!.eventId]!;
    expect(splitKeys(gEv['exdates'] as String), hasLength(1));
    expectAllInSync();
  });

  test('completing an occurrence of a series does not touch the calendars', () async {
    final t = await addTask('Water plants', rrule: 'FREQ=DAILY');
    await engine.syncAll();
    final writes = google.writes + outlook.writes + local.writes;
    RepeatSeries.completeOccurrence(t);
    await tdb.db.saveTaskAt(0);
    await engine.syncAll();
    expect(google.writes + outlook.writes + local.writes, writes);
    expect(t.doneDates, hasLength(1));
  });

  test('a linked task outside a windowed calendar view is not deleted', () async {
    final windowed = WindowedFake('local');
    final e = SyncEngine(db: tdb.db, remotes: {'local': windowed});
    tdb.db.syncToCalendars = {'google': 'none', 'outlook': 'none', 'local': 'l-cal'};
    await addTask('Far away', date: utcDay(40));
    await e.syncAll();
    expect(windowed.events.length, 1); // pushed (has no link yet)
    final r = await e.syncAll(); // now out of view on the next fetch
    expect(r.hubDeleted, 0);
    expect(tdb.db.toDoList, hasLength(1));
  });

  test('random edits on all sides converge with no duplicates', () async {
    final rnd = Random(42);
    for (var i = 0; i < 6; i++) {
      await addTask('T$i', rrule: i.isEven ? null : 'FREQ=WEEKLY');
    }
    await engine.syncAll();
    for (var round = 0; round < 25; round++) {
      final remotes = [google, outlook, local];
      final r = remotes[rnd.nextInt(3)];
      switch (rnd.nextInt(5)) {
        case 0: // rename in a calendar
          if (r.events.isNotEmpty) {
            final id = r.events.keys.elementAt(rnd.nextInt(r.events.length));
            r.userEdit(id, {'title': 'R$round'});
          }
        case 1: // rename in the app
          if (tdb.db.toDoList.isNotEmpty) {
            final i = rnd.nextInt(tdb.db.toDoList.length);
            tdb.db.toDoList[i].name = 'A$round';
            await tdb.db.saveTaskAt(i);
          }
        case 2: // add in the app
          await addTask('N$round');
        case 3: // a calendar goes offline for this run
          r.offline = true;
        case 4: // delete in the app
          if (tdb.db.toDoList.length > 2) {
            await tdb.db.removeTasks([tdb.db.toDoList[rnd.nextInt(tdb.db.toDoList.length)]]);
          }
      }
      await engine.syncAll();
      for (final x in remotes) {
        x.offline = false;
      }
    }
    await engine.syncAll();
    await engine.syncAll();
    expectAllInSync();
  });
}
