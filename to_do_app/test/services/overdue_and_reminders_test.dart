import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/models/grouping_mode.dart';
import 'package:to_do_app/services/group_tasks_service.dart';
import 'package:to_do_app/services/notification_service.dart';
import 'package:to_do_app/services/overdue_service.dart';
import 'package:to_do_app/sync/repeat_series.dart';

import '../helpers/test_data.dart';

void main() {
  late TestDb tdb;
  setUpAll(() => initTestTimeZone()); // Asia/Colombo, UTC+5:30
  setUp(() async => tdb = await TestDb.open());
  tearDown(() => tdb.dispose());

  // 2 Dec 2026, 10:00 in Colombo.
  final now = DateTime.utc(2026, 12, 2, 4, 30);

  group('move overdue to today', () {
    test('picks only open one-off tasks due on an earlier day', () {
      final tasks = [
        makeTask('late', dueDate: '2026-11-28', dueTime: '09:00'),
        makeTask('today', dueDate: '2026-12-02', dueTime: '01:00'),
        makeTask('done', dueDate: '2026-11-28', completed: true),
        makeTask('repeating', dueDate: '2026-11-28', repeatType: 'daily'),
        makeTask('no date', dueDate: null),
        makeTask('future', dueDate: '2026-12-05'),
      ];
      expect(OverdueService.overdue(tasks, nowUtc: now).map((t) => t.name), ['late']);
    });

    test('uses the user\'s day, not the UTC one', () {
      // 20:00 UTC on 1 Dec is 01:30 on 2 Dec in Colombo: today, not overdue.
      final t = makeTask('early', dueDate: '2026-12-01', dueTime: '20:00');
      expect(OverdueService.isOverdue(t, nowUtc: now), isFalse);
      // 18:00 UTC on 1 Dec is 23:30 on 1 Dec in Colombo: overdue.
      final u = makeTask('late', dueDate: '2026-12-01', dueTime: '18:00');
      expect(OverdueService.isOverdue(u, nowUtc: now), isTrue);
    });

    test('moves them to today keeping the time of day, saves, and undoes', () async {
      final a = makeTask('a', dueDate: '2026-11-20', dueTime: '03:30', id: 'a'); // 09:00 local
      final b = makeTask('b', dueDate: '2026-11-30', dueTime: null, id: 'b');
      final c = makeTask('c', dueDate: '2026-12-09', dueTime: '03:30', id: 'c');
      for (final t in [a, b, c]) {
        await tdb.db.appendTask(t);
      }
      final undo = await OverdueService.moveToToday(tdb.db, tdb.db.toDoList, nowUtc: now);
      expect(undo.map((u) => u.id), ['a', 'b']);
      expect(RepeatSeries.toWall(RepeatSeries.dueUtc(a)!), DateTime(2026, 12, 2, 9, 0));
      expect(b.dueDate, '2026-12-02');
      expect(b.dueTime, isNull);
      expect(c.dueDate, '2026-12-09');
      expect(a.updatedAt, isNotNull, reason: 'stamped, so calendars take the change');

      tdb.db.loadData();
      expect(tdb.db.toDoList.firstWhere((t) => t.id == 'a').dueDate, '2026-12-02');

      await OverdueService.undo(tdb.db, undo);
      final back = tdb.db.toDoList.firstWhere((t) => t.id == 'a');
      expect((back.dueDate, back.dueTime), ('2026-11-20', '03:30'));
    });
  });

  group('default grouping', () {
    test('groups by the user\'s day', () {
      // Built relative to the real clock: a task due 1 minute ago (UTC
      // values) is today for the user, whatever its UTC date says.
      final nowUtc = DateTime.now().toUtc();
      String two(int v) => v.toString().padLeft(2, '0');
      String date(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';
      final wall = RepeatSeries.toWall(nowUtc);
      final startOfDayUtc = RepeatSeries.fromWall(DateTime(wall.year, wall.month, wall.day, 0, 1));
      final t = makeTask('just after midnight',
          dueDate: date(startOfDayUtc), dueTime: '${two(startOfDayUtc.hour)}:${two(startOfDayUtc.minute)}');
      final g = GroupTasksService.groupTasksByMode([t], GroupingMode.Default, false);
      expect(g['today']!.map((t) => t.name), ['just after midnight']);
    });
  });

  group('reminder payload', () {
    test('round trip, with commas in the task name', () {
      const p = ReminderPayload(
        taskId: 't1',
        priority: 'High',
        due: '2026-12-02 10:00:00.000',
        title: 'Task Reminder',
        body: 'Buy eggs, milk, bread',
        ids: [1, 2, 3],
      );
      final back = ReminderPayload.decode(p.encode())!;
      expect(back.taskId, 't1');
      expect(back.body, 'Buy eggs, milk, bread');
      expect(back.ids, [1, 2, 3]);
    });

    test('reads reminders scheduled by older versions', () {
      final old = ['t1', 'Medium', DateTime(2026, 12, 2, 10), 'Task Reminder',
          'Buy eggs, milk', [11, 22]].toString();
      final p = ReminderPayload.decode(old)!;
      expect(p.taskId, 't1');
      expect(p.priority, 'Medium');
      expect(p.body, 'Buy eggs, milk');
      expect(p.ids, [11, 22]);
    });

    test('from the schedulers\' list', () {
      final p = ReminderPayload.fromList(['t1', 'Low', 'due', 'Task Reminder', 'Walk', [5]]);
      expect((p.taskId, p.priority, p.body), ('t1', 'Low', 'Walk'));
      expect(p.ids, [5]);
    });

    test('rubbish is ignored', () {
      expect(ReminderPayload.decode(null), isNull);
      expect(ReminderPayload.decode('hello'), isNull);
      expect(ReminderPayload.decode('{bad json'), isNull);
    });

    test('a task\'s snooze id is stable and its own', () {
      expect(ReminderPayload.snoozeIdFor('a'), ReminderPayload.snoozeIdFor('a'));
      expect(ReminderPayload.snoozeIdFor('a'), isNot(ReminderPayload.snoozeIdFor('b')));
    });
  });
}
