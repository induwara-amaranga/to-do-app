import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/sync/merge.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/sync/sync_engine.dart';
import 'package:to_do_app/sync/sync_models.dart';

import '../helpers/test_data.dart';
import 'sync_engine_test.dart' show FakeRemote;

/// One provider account with several calendars (the real adapters take the
/// calendar id on every call).
class FakeAccount implements CalendarRemote {
  FakeAccount(this.key);
  @override
  final String key;
  final Map<String, FakeRemote> cals = {};
  FakeRemote cal(String id) => cals.putIfAbsent(id, () => FakeRemote('$key-$id'));

  @override
  Future<void> prepare() async {}
  @override
  Future<List<RemoteEvent>> listAll(String calendarId) => cal(calendarId).listAll(calendarId);
  @override
  Future<RemoteEvent> create(String calendarId, Fields fields, String taskId) =>
      cal(calendarId).create(calendarId, fields, taskId);
  @override
  Future<RemoteEvent> update(String calendarId, String eventId, Fields fields, String taskId,
          {Fields? previous, String? etag}) =>
      cal(calendarId).update(calendarId, eventId, fields, taskId, previous: previous, etag: etag);
  @override
  Future<void> delete(String calendarId, String eventId) => cal(calendarId).delete(calendarId, eventId);
}

Map<String, Object?> eventFields(String title, {int inDays = 2, String notes = ''}) => {
  'title': title,
  'notes': notes,
  'start': RepeatSeries.isoMinute(() {
    final n = DateTime.now().toUtc().add(Duration(days: inDays));
    return DateTime.utc(n.year, n.month, n.day, 9);
  }()),
  'rrule': '',
  'exdates': '',
  'completed': false,
};

void main() {
  late TestDb tdb;
  late FakeAccount google, outlook;
  late SyncEngine engine;

  setUpAll(() => initTestTimeZone());

  setUp(() async {
    tdb = await TestDb.open();
    google = FakeAccount('google');
    outlook = FakeAccount('outlook');
    tdb.db.syncToCalendars = {'google': 'none', 'outlook': 'none', 'local': 'none'};
    engine = SyncEngine(db: tdb.db, remotes: {'google': google, 'outlook': outlook});
  });

  tearDown(() => tdb.dispose());

  Future<void> addTask(String name) => tdb.db.appendTask(
    makeTask(name, dueDate: utcDay(3), dueTime: '10:00', id: 'task-$name'),
  );

  group('app → calendar', () {
    const up = OneWayCalendar(
      remote: 'google',
      calendarId: 'work',
      name: 'Work',
      direction: OneWayDirection.up,
    );

    setUp(() async => tdb.db.setOneWayCalendar(up));

    test('copies every task, leaves the user\'s own events alone', () async {
      final work = google.cal('work');
      work.events['mine'] = eventFields('Team lunch');
      await addTask('Report');
      await addTask('Gym');
      final r = await engine.syncAll();
      expect(r.ok, isTrue);
      expect(work.events.length, 3);
      expect(work.events['mine']!['title'], 'Team lunch');
      expect(tdb.db.toDoList.map((t) => t.name), isNot(contains('Team lunch')));
    });

    test('calendar edits are overwritten, deletions put back', () async {
      final work = google.cal('work');
      await addTask('Report');
      await engine.syncAll();
      final id = work.idForTitle('Report');
      work.userEdit(id, {'title': 'Hacked'});
      await engine.syncAll();
      expect(work.events[id]!['title'], 'Report');
      expect(tdb.db.toDoList.single.name, 'Report');

      work.events.clear();
      await engine.syncAll();
      expect(work.events.values.single['title'], 'Report');
      expect(tdb.db.toDoList, hasLength(1));
    });

    test('app edits and deletions reach the calendar', () async {
      final work = google.cal('work');
      await addTask('Report');
      await engine.syncAll();
      tdb.db.toDoList.single.name = 'Final report';
      await tdb.db.saveTaskAt(0);
      await engine.syncAll();
      expect(work.events.values.single['title'], 'Final report');

      await tdb.db.removeTasks([tdb.db.toDoList.single]);
      await engine.syncAll();
      expect(work.events, isEmpty);
    });

    test('lost links: events are matched by marker, not copied again', () async {
      final work = google.cal('work');
      await addTask('Report');
      await engine.syncAll();
      await tdb.db.removeLinksFor(up.linkKey);
      await engine.syncAll();
      expect(work.events.length, 1);
    });

    group('two phones copying into the same calendar', () {
      setUp(() => EventMarker.installId = 'phoneA');
      tearDown(() => EventMarker.installId = '');

      test("the other phone's events are left alone", () async {
        final work = google.cal('work');
        await addTask('Report');
        // Phone B's copy of a task phone A doesn't have.
        work.events['b1'] = eventFields('Phone B task');
        work.markers['b1'] = 'task-only-on-b';
        work.writers['b1'] = 'phoneB';
        // Phone B's copy of a task both phones share (via two-way sync).
        work.events['b2'] = eventFields('Report');
        work.markers['b2'] = 'task-Report';
        work.writers['b2'] = 'phoneB';
        await engine.syncAll();
        await engine.syncAll();
        expect(work.events.keys, containsAll(['b1', 'b2']));
        expect(tdb.db.toDoList.map((t) => t.name), ['Report']);
      });

      test('its own leftovers, and old unmarked-writer ones, are cleaned up', () async {
        final work = google.cal('work');
        work.events['a1'] = eventFields('Deleted on A');
        work.markers['a1'] = 'gone-task';
        work.writers['a1'] = 'phoneA';
        work.events['old'] = eventFields('Before install ids');
        work.markers['old'] = 'gone-task-2';
        await engine.syncAll();
        expect(work.events, isEmpty);
      });

      test('events it writes carry its install id', () async {
        await addTask('Report');
        await engine.syncAll();
        expect(google.cal('work').writers.values.single, 'phoneA');
      });
    });

    test('works next to two-way sync of the same provider', () async {
      tdb.db.syncToCalendars = {'google': 'todo', 'outlook': 'none', 'local': 'none'};
      await addTask('Report');
      await engine.syncAll();
      expect(google.cal('todo').events.length, 1);
      expect(google.cal('work').events.length, 1);
    });
  });

  group('calendar → app', () {
    const down = OneWayCalendar(
      remote: 'google',
      calendarId: 'school',
      name: 'School',
      direction: OneWayDirection.down,
    );

    setUp(() async => tdb.db.setOneWayCalendar(down));

    test('events become tasks; nothing is written to the calendar', () async {
      final school = google.cal('school');
      school.events['e1'] = eventFields('Exam');
      school.events['e2'] = eventFields('Lab');
      await addTask('Own task');
      final r = await engine.syncAll();
      expect(r.hubCreated, 2);
      expect(tdb.db.toDoList.map((t) => t.name).toSet(), {'Own task', 'Exam', 'Lab'});
      expect(school.writes, 0);
      expect(school.events.length, 2);

      await engine.syncAll(); // no duplicates on the next run
      expect(tdb.db.toDoList, hasLength(3));
    });

    test('calendar changes update the task; app edits never go up', () async {
      final school = google.cal('school');
      school.events['e1'] = eventFields('Exam');
      await engine.syncAll();
      final task = tdb.db.toDoList.single;

      task.note = 'bring calculator';
      await tdb.db.saveTaskAt(0);
      school.userEdit('e1', {'title': 'Final exam'});
      await engine.syncAll();
      expect(task.name, 'Final exam');
      expect(task.note, 'bring calculator'); // app edit kept
      expect(school.events['e1']!['notes'], ''); // and not sent up
      expect(school.writes, 0);
    });

    test('deleted in the app stays deleted', () async {
      final school = google.cal('school');
      school.events['e1'] = eventFields('Exam');
      await engine.syncAll();
      await tdb.db.removeTasks([tdb.db.toDoList.single]);
      await engine.syncAll();
      expect(tdb.db.toDoList, isEmpty);
      expect(school.events.length, 1);
    });

    test('deleted in the calendar deletes an unchanged task, keeps an edited one', () async {
      final school = google.cal('school');
      school.events['e1'] = eventFields('Exam');
      school.events['e2'] = eventFields('Lab');
      await engine.syncAll();
      final lab = tdb.db.toDoList.firstWhere((t) => t.name == 'Lab');
      lab.completed = true;
      await tdb.db.saveTaskAt(tdb.db.toDoList.indexOf(lab));
      school.events.clear();
      final r = await engine.syncAll();
      expect(r.hubDeleted, 1);
      expect(tdb.db.toDoList.map((t) => t.name), ['Lab']);
    });

    test('an existing task with the same title and time is linked, not duplicated', () async {
      final school = google.cal('school');
      await addTask('Exam');
      final tf = TaskFields.of(tdb.db.toDoList.single);
      school.events['e1'] = {...tf};
      final r = await engine.syncAll();
      expect(r.hubCreated, 0);
      expect(tdb.db.toDoList, hasLength(1));
    });

    test('copied tasks reach other providers but not the same provider', () async {
      tdb.db.syncToCalendars = {'google': 'todo', 'outlook': 'o-todo', 'local': 'none'};
      google.cal('school').events['e1'] = eventFields('Exam');
      await engine.syncAll();
      expect(google.cal('todo').events, isEmpty);
      expect(outlook.cal('o-todo').events.values.single['title'], 'Exam');
    });

    test('feeds an app → calendar mirror of another provider', () async {
      await tdb.db.setOneWayCalendar(const OneWayCalendar(
        remote: 'outlook',
        calendarId: 'mirror',
        name: 'Mirror',
        direction: OneWayDirection.up,
      ));
      google.cal('school').events['e1'] = eventFields('Exam');
      await engine.syncAll();
      expect(outlook.cal('mirror').events.values.single['title'], 'Exam');
    });

    test('removing it keeps the tasks and forgets the links', () async {
      google.cal('school').events['e1'] = eventFields('Exam');
      await engine.syncAll();
      await tdb.db.removeOneWayCalendar(down);
      expect(tdb.db.linksFor(down.linkKey), isEmpty);
      expect(tdb.db.oneWayCalendars, isEmpty);
      expect(tdb.db.toDoList, hasLength(1));
      tdb.db.loadData();
      expect(tdb.db.oneWayCalendars, isEmpty);
    });
  });

  test('event markers round-trip with and without an install id', () {
    expect(EventMarker.decode('abc-1@ph1'), (taskId: 'abc-1', writer: 'ph1'));
    expect(EventMarker.decode('abc-1'), (taskId: 'abc-1', writer: null));
    expect(EventMarker.decode(null), (taskId: null, writer: null));
    EventMarker.installId = 'ph1';
    expect(EventMarker.encode('abc-1'), 'abc-1@ph1');
    expect(EventMarker.isMine('ph1'), isTrue);
    expect(EventMarker.isMine('ph2'), isFalse);
    expect(EventMarker.isMine(null), isTrue);
    EventMarker.installId = '';
    expect(EventMarker.encode('abc-1'), 'abc-1');
  });

  test('the install id is made once and kept', () {
    final id = tdb.db.installId;
    expect(id, isNotEmpty);
    expect(tdb.db.installId, id);
  });

  test('one-way calendars are saved and loaded', () async {
    await tdb.db.setOneWayCalendar(const OneWayCalendar(
      remote: 'outlook',
      calendarId: 'abc',
      name: 'Holidays',
      direction: OneWayDirection.down,
    ));
    tdb.db.loadData();
    final c = tdb.db.oneWayCalendars.single;
    expect(c.name, 'Holidays');
    expect(c.direction, OneWayDirection.down);
    expect(OneWayCalendar.providerOf(c.linkKey), 'outlook');
  });
}
