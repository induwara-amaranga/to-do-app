import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/data/backup.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/models/deleted_task.dart';
import 'package:to_do_app/models/sub_task.dart';
import 'package:to_do_app/sync/sync_engine.dart';

import '../helpers/test_data.dart';
import '../sync/sync_engine_test.dart' show FakeRemote;

void main() {
  late TestDb tdb;
  ToDoDataBase db() => tdb.db;

  setUpAll(() => initTestTimeZone());
  setUp(() async => tdb = await TestDb.open());
  tearDown(() => tdb.dispose());

  group('bin storage', () {
    test('keeps every user field and lists newest first', () async {
      final a = makeTask('Old', id: 'a')
        ..note = 'n'
        ..subtasks = [SubTask(name: 's', completed: true)];
      final b = makeTask('New', id: 'b');
      final now = DateTime.utc(2026, 12, 10, 8);
      await db().addToBin([a], nowUtc: now.subtract(const Duration(days: 1)));
      await db().addToBin([b], from: 'google', nowUtc: now);

      final bin = db().deletedTasks;
      expect(bin.map((d) => d.task.id), ['b', 'a']);
      expect(bin.first.from, 'google');
      expect(bin.first.fromLabel, 'Deleted in Google Calendar');
      expect(bin.last.task.note, 'n');
      expect(bin.last.task.subtasks.single.completed, isTrue);
    });

    test('survives a restart', () async {
      await db().addToBin([makeTask('Keep', id: 'k')]);
      final fresh = ToDoDataBase();
      expect(fresh.deletedTasks.single.task.name, 'Keep');
    });

    test('purge removes entries older than 30 days only', () async {
      final now = DateTime.utc(2026, 12, 10);
      await db().addToBin([makeTask('Old', id: 'old')],
          nowUtc: now.subtract(const Duration(days: 31)));
      await db().addToBin([makeTask('Recent', id: 'recent')],
          nowUtc: now.subtract(const Duration(days: 29)));
      expect(await db().purgeBin(nowUtc: now), 1);
      expect(db().deletedTasks.map((d) => d.task.id), ['recent']);
    });

    test('delete forever and empty', () async {
      await db().addToBin([makeTask('A', id: 'a'), makeTask('B', id: 'b')]);
      await db().removeFromBin(['a']);
      expect(db().deletedTasks.map((d) => d.task.id), ['b']);
      await db().emptyBin();
      expect(db().deletedTasks, isEmpty);
    });

    test('damaged records are ignored', () {
      expect(DeletedTask.fromMap('x'), isNull);
      expect(DeletedTask.fromMap({'task': {'id': 'a'}, 'deletedAt': 'no'}), isNull);
    });
  });

  group('restore', () {
    test('puts the task back with its id, at the end, without old reminders', () async {
      await db().appendTask(makeTask('Stays', id: 'stays'));
      final t = makeTask('Back', id: 'back')..notificationIds = [5];
      await db().addToBin([t]);

      final restored = await db().restoreFromBin('back');
      expect(restored!.id, 'back');
      expect(restored.notificationIds, isEmpty);
      expect(restored.updatedAt, isNotNull);
      expect(db().toDoList.map((t) => t.id), ['stays', 'back']);
      expect(db().deletedTasks, isEmpty);
      db().loadData();
      expect(db().toDoList.map((t) => t.id), ['stays', 'back']);
    });

    test('an id already in the list is not duplicated', () async {
      await db().appendTask(makeTask('Here', id: 'same'));
      await db().addToBin([makeTask('Here', id: 'same')]);
      await db().restoreFromBin('same');
      expect(db().toDoList, hasLength(1));
      expect(db().deletedTasks, isEmpty);
    });

    test('unknown id returns null', () async {
      expect(await db().restoreFromBin('nope'), isNull);
    });
  });

  group('with sync', () {
    late FakeRemote google, outlook;
    late SyncEngine engine;

    setUp(() {
      google = FakeRemote('google');
      outlook = FakeRemote('outlook', reportsExdates: false);
      db().syncToCalendars = {'google': 'g', 'outlook': 'o', 'local': 'none'};
      engine = SyncEngine(db: db(), remotes: {'google': google, 'outlook': outlook});
    });

    Future<void> addSynced(String name) async {
      await db().appendTask(makeTask(name, dueDate: utcDay(3), id: 'task-$name'));
      await engine.syncAll();
    }

    test('a task deleted in a calendar goes to the bin, saying which one', () async {
      await addSynced('Dentist');
      google.events.clear();
      await engine.syncAll();
      expect(db().toDoList, isEmpty);
      final d = db().deletedTasks.single;
      expect(d.task.id, 'task-Dentist');
      expect(d.from, 'google');
    });

    test('restoring a task deleted in a calendar puts it back in every calendar once',
        () async {
      await addSynced('Dentist');
      google.events.clear();
      await engine.syncAll();
      expect(outlook.events, isEmpty);

      await db().restoreFromBin('task-Dentist');
      await engine.syncAll();
      expect(db().toDoList.single.id, 'task-Dentist');
      expect(google.events, hasLength(1));
      expect(outlook.events, hasLength(1));
      await engine.syncAll(); // stable
      expect(google.events, hasLength(1));
      expect(db().toDoList, hasLength(1));
    });

    test('restored before the delete reached the calendars: events are re-linked, not copied',
        () async {
      await addSynced('Report');
      final t = db().toDoList.single;
      await db().addToBin([t]);
      await db().removeTasks([t]); // no sync in between (offline)
      await db().restoreFromBin(t.id);
      await engine.syncAll();
      expect(google.events, hasLength(1));
      expect(outlook.events, hasLength(1));
      expect(db().toDoList, hasLength(1));
    });
  });

  test('restoring a backup bins the tasks it removes', () async {
    await db().appendTask(makeTask('Newer', id: 'newer'));
    await db().appendTask(makeTask('Both', id: 'both'));
    await BackupCodec.restore(
      db(),
      BackupData(
        tasks: [makeTask('Both', id: 'both')],
        categories: const [],
        hidingCategories: const [],
      ),
    );
    expect(db().toDoList.map((t) => t.id), ['both']);
    expect(db().deletedTasks.map((d) => d.task.id), ['newer']);
  });
}
