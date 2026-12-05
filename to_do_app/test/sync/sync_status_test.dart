import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/services/reminder_rescheduler.dart';
import 'package:to_do_app/sync/sync_engine.dart';
import 'package:to_do_app/sync/sync_models.dart';

import '../helpers/test_data.dart';
import 'sync_engine_test.dart' show FakeRemote;

void main() {
  late TestDb tdb;
  late SyncEngine engine;
  late FakeRemote google, outlook;
  final cancelled = <int>[];

  setUpAll(() => initTestTimeZone());

  setUp(() async {
    tdb = await TestDb.open();
    google = FakeRemote('google');
    outlook = FakeRemote('outlook');
    tdb.db.syncToCalendars = {'google': 'g-cal', 'outlook': 'o-cal', 'local': 'none'};
    cancelled.clear();
    engine = SyncEngine(db: tdb.db, remotes: {'google': google, 'outlook': outlook})
      ..cancelNotifications = (ids) async => cancelled.addAll(ids);
  });

  tearDown(() => tdb.dispose());

  Future<Task> addTask(String name, {int reminder = -1}) async {
    final t = makeTask(name, dueDate: utcDay(3), dueTime: '10:00', id: 'task-$name',
        reminderAmount: reminder, reminderType: reminder >= 0 ? 'minutes' : 'none');
    await tdb.db.appendTask(t);
    return t;
  }

  group('sync status', () {
    test('a successful run records the time per calendar', () async {
      await addTask('Report');
      await engine.syncAll();
      final s = tdb.db.syncStatuses;
      expect(s.keys.toSet(), {'google', 'outlook'});
      expect(s['google']!.lastOkAt, isNotNull);
      expect(s['google']!.hasError, isFalse);
    });

    test('an error is recorded with its kind, and cleared by the next good run', () async {
      engine.classifyError = (key, e) => (kind: 'offline', detail: '$e');
      await engine.syncAll();
      final okAt = tdb.db.syncStatuses['google']!.lastOkAt;

      google.offline = true;
      await engine.syncAll();
      var g = tdb.db.syncStatuses['google']!;
      expect(g.hasError, isTrue);
      expect(g.errorKind, 'offline');
      expect(g.lastOkAt, okAt, reason: 'the last good sync is kept');
      expect(tdb.db.syncStatuses['outlook']!.hasError, isFalse);

      google.offline = false;
      await engine.syncAll();
      g = tdb.db.syncStatuses['google']!;
      expect(g.hasError, isFalse);
      expect(g.errorKind, isNull);
    });

    test('background runs record successes but not errors', () async {
      engine.recordErrors = false;
      google.offline = true;
      await engine.syncAll();
      expect(tdb.db.syncStatuses['google']?.hasError ?? false, isFalse);
      expect(tdb.db.syncStatuses['outlook']!.lastOkAt, isNotNull);
    });

    test('one-way calendars get their own status', () async {
      tdb.db.oneWayCalendars = [
        const OneWayCalendar(remote: 'google', calendarId: 'family', name: 'Family',
            direction: OneWayDirection.up),
      ];
      await addTask('Report');
      await engine.syncAll();
      expect(tdb.db.syncStatuses['up:google:family']!.lastOkAt, isNotNull);
    });

    test('settled conflicts are kept for the user to check, newest first, capped', () async {
      final t = await addTask('Report');
      await engine.syncAll();
      t.name = 'Report (app)';
      t.updatedAt = DateTime.now().toUtc().toIso8601String();
      await tdb.db.saveTaskAt(0);
      google.userEdit(google.idForTitle('Report'), {'title': 'Report (calendar)'});
      await engine.syncAll();
      final c = tdb.db.syncConflicts;
      expect(c, isNotEmpty);
      expect(c.first.text, contains('title'));

      tdb.db.addSyncConflicts([for (var i = 0; i < 40; i++) SyncConflict(DateTime.now(), 'c$i')]);
      expect(tdb.db.syncConflicts, hasLength(30));
      expect(tdb.db.syncConflicts.first.text, 'c0');
      tdb.db.clearSyncConflicts();
      expect(tdb.db.syncConflicts, isEmpty);
    });

    test('a stop request ends the run between calendars', () async {
      await addTask('Report');
      var calls = 0;
      engine.shouldStop = () => ++calls > 1; // stop after the first calendar
      await engine.syncAll();
      final synced = [google, outlook].where((r) => r.events.isNotEmpty).length;
      expect(synced, 1);
    });
  });

  group('reminders a sync moved', () {
    test('are cancelled, queued, and scheduled again', () async {
      final t = await addTask('Dentist', reminder: 10);
      t.notificationIds = [41, 42];
      await tdb.db.saveTaskAt(0);
      await engine.syncAll();

      // Moved in Google Calendar.
      final id = google.idForTitle('Dentist');
      final start = google.events[id]!['start'] as String;
      google.userEdit(id, {'start': start.replaceFirst('T10:00', 'T14:00')});
      await engine.syncAll();

      expect(cancelled, [41, 42]);
      expect(tdb.db.toDoList.single.dueTime, '14:00');
      expect(tdb.db.remindersToReschedule, {'task-Dentist'});

      final scheduled = <String>[];
      final n = await ReminderRescheduler.run(tdb.db, schedule: (task, db) async {
        scheduled.add('${task.name} ${task.dueTime}');
      });
      expect(n, 1);
      expect(scheduled, ['Dentist 14:00']);
      expect(tdb.db.remindersToReschedule, isEmpty);
    });

    test('tasks without a reminder are not queued', () async {
      await addTask('Walk');
      await engine.syncAll();
      final id = google.idForTitle('Walk');
      final start = google.events[id]!['start'] as String;
      google.userEdit(id, {'start': start.replaceFirst('T10:00', 'T11:00')});
      await engine.syncAll();
      expect(tdb.db.remindersToReschedule, isEmpty);
    });

    test('a task deleted in a calendar is not queued, and stale ids are dropped', () async {
      final t = await addTask('Dentist', reminder: 10);
      t.notificationIds = [7];
      await tdb.db.saveTaskAt(0);
      await engine.syncAll();
      google.events.remove(google.idForTitle('Dentist'));
      await engine.syncAll();
      expect(tdb.db.toDoList, isEmpty);
      expect(cancelled, contains(7));
      expect(tdb.db.remindersToReschedule, isEmpty);

      tdb.db.addReminderToReschedule('gone');
      expect(await ReminderRescheduler.run(tdb.db, schedule: (_, __) async {}), 0);
      expect(tdb.db.remindersToReschedule, isEmpty);
    });

    test('the queue survives a restart', () async {
      tdb.db.addReminderToReschedule('a');
      tdb.db.addReminderToReschedule('b');
      tdb.db.loadData();
      expect(tdb.db.remindersToReschedule, {'a', 'b'});
    });
  });

  test('background sync is on by default and can be switched off', () {
    expect(tdb.db.backgroundSync, isTrue);
    tdb.db.backgroundSync = false;
    expect(tdb.db.backgroundSync, isFalse);
  });
}
