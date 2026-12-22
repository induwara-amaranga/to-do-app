import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/models/settings.dart';
import 'package:to_do_app/services/widget_service.dart';
import 'package:to_do_app/sync/repeat_series.dart';

import '../helpers/test_data.dart';

/// [WidgetStore] in memory: what the widget would read from SharedPreferences.
class _MemoryStore implements WidgetStore {
  final values = <String, String>{};
  int redraws = 0;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> redraw() async => redraws++;
}

void main() {
  late TestDb tdb;
  late _MemoryStore store;
  setUpAll(() => initTestTimeZone()); // Asia/Colombo, UTC+5:30
  setUp(() async {
    tdb = await TestDb.open();
    store = _MemoryStore();
    WidgetService.store = store;
    tdb.db.settings = const AppSettings(
      widgetPriorityOnly: false,
      widgetTaskCount: 5,
    );
  });
  tearDown(() async {
    WidgetService.store = const HomeWidgetStore();
    await tdb.dispose();
  });

  // Friday 18 Dec 2026, 10:00 in Colombo.
  final now = DateTime.utc(2026, 12, 18, 4, 30);

  List<Map> rows(Map<String, dynamic> snap, String day) => [
    for (final r in snap['tasks'] as List)
      if ((r as Map)['day'] == day) r,
  ];
  List<String> names(Map<String, dynamic> snap, String day) => [
    for (final r in rows(snap, day)) r['name'] as String,
  ];

  group('snapshot', () {
    test('holds today and tomorrow with their start and end instants', () {
      final snap = WidgetService.buildSnapshot(tdb.db, nowUtc: now);
      final days = snap['days'] as List;
      expect(days.map((d) => d['key']), ['2026-12-18', '2026-12-19']);
      // Midnight in Colombo is 18:30 UTC the day before.
      expect(
        days[0]['start'],
        DateTime.utc(2026, 12, 17, 18, 30).millisecondsSinceEpoch,
      );
      expect(days[0]['end'], days[1]['start']);
      expect((snap['labels'] as Map)['left'], '%d left');
      expect(jsonDecode(jsonEncode(snap)), isA<Map>(), reason: 'plain JSON');
    });

    test('places tasks on the user\'s day, overdue first, then by time', () {
      tdb.db.toDoList.addAll([
        makeTask(
          'late afternoon',
          dueDate: '2026-12-18',
          dueTime: '10:30',
        ), // 16:00
        makeTask('morning', dueDate: '2026-12-18', dueTime: '02:30'), // 08:00
        makeTask('no time', dueDate: '2026-12-18', dueTime: null),
        makeTask('overdue', dueDate: '2026-12-15', dueTime: '03:30'),
        // 19:00 UTC on the 18th is 00:30 on the 19th in Colombo.
        makeTask('after midnight', dueDate: '2026-12-18', dueTime: '19:00'),
        makeTask('next week', dueDate: '2026-12-25'),
        makeTask('undated', dueDate: null),
      ]);
      final snap = WidgetService.buildSnapshot(tdb.db, nowUtc: now);
      expect(names(snap, '2026-12-18'), [
        'overdue',
        'morning',
        'late afternoon',
        'no time',
      ]);
      final first = rows(snap, '2026-12-18').first;
      expect(first['overdue'], isTrue);
      expect(first['time'], 'Overdue · 15 Dec');
      expect(rows(snap, '2026-12-18')[1]['time'], '8:00 AM');
      // Tomorrow: today's open tasks would be overdue by then.
      expect(names(snap, '2026-12-19').first, 'overdue');
      expect(names(snap, '2026-12-19'), contains('after midnight'));
    });

    test('a repeating task shows once on each day it occurs, done per day', () {
      final gym = makeTask(
        'gym',
        dueDate: '2026-12-18',
        dueTime: '01:30',
        repeatType: 'daily',
      );
      RepeatSeries.completeOccurrence(gym, nowUtc: now); // today's done
      tdb.db.toDoList.add(gym);
      final snap = WidgetService.buildSnapshot(tdb.db, nowUtc: now);
      final today = rows(snap, '2026-12-18').single;
      final tomorrow = rows(snap, '2026-12-19').single;
      expect(
        (today['repeat'], today['done'], today['time']),
        (true, true, '7:00 AM'),
      );
      expect((tomorrow['done'], tomorrow['time']), (false, '7:00 AM'));
    });

    test('follows the widget settings and time format', () {
      tdb.db.toDoList.addAll([
        makeTask('low', dueDate: '2026-12-18', priority: 'Low'),
        makeTask(
          'high',
          dueDate: '2026-12-18',
          dueTime: '08:30',
          priority: 'High',
        ),
        makeTask('done', dueDate: '2026-12-18', completed: true),
      ]);
      tdb.db.settings = const AppSettings(
        widgetPriorityOnly: true,
        widgetTaskCount: 12,
        widgetStyle: 'Minimal',
        timeFormat: '24 hour',
        darkMode: true,
        accentColor: 0xFF2F6FDF,
      );
      final snap = WidgetService.buildSnapshot(tdb.db, nowUtc: now);
      expect(names(snap, '2026-12-18'), [
        'high',
        'done',
      ], reason: 'done last; low hidden');
      expect(
        (snap['days'] as List).first['hiddenOpen'],
        1,
        reason: 'the hidden open task is counted, so the widget never '
            'says "All done!" while it is open',
      );
      expect(rows(snap, '2026-12-18').first['time'], '14:00');
      expect(
        snap['maxRows'],
        WidgetService.maxRows,
        reason: 'the widget has 8 rows',
      );
      expect(
        (snap['style'], snap['dark'], snap['accent']),
        ('Minimal', true, '#2f6fdf'),
      );
    });

    test('labels follow the app language', () {
      tdb.db.settings = const AppSettings(language: 'Tamil');
      final snap = WidgetService.buildSnapshot(tdb.db, nowUtc: now);
      expect((snap['labels'] as Map)['left'], '%d மீதம்');
      tdb.db.settings = const AppSettings(language: 'Spanish');
      expect(
        (WidgetService.buildSnapshot(tdb.db, nowUtc: now)['labels']
            as Map)['left'],
        'Quedan %d',
      );
      tdb.db.settings = const AppSettings(language: 'German'); // not offered
      expect(
        (WidgetService.buildSnapshot(tdb.db, nowUtc: now)['labels']
            as Map)['left'],
        '%d left',
      );
    });
  });

  group('ticks from the widget', () {
    test(
      'show at once: a one-off task on all its rows, a repeating one on its day',
      () {
        final snap = {
          'tasks': [
            {'id': 'a', 'day': '2026-12-18', 'done': false, 'repeat': false},
            {'id': 'a', 'day': '2026-12-19', 'done': false, 'repeat': false},
            {'id': 'r', 'day': '2026-12-18', 'done': false, 'repeat': true},
            {'id': 'r', 'day': '2026-12-19', 'done': false, 'repeat': true},
          ],
        };
        WidgetService.overlay(snap, const [
          WidgetAction(taskId: 'a', day: '2026-12-18', done: true),
          WidgetAction(taskId: 'r', day: '2026-12-18', done: true),
        ]);
        expect(
          [for (final r in snap['tasks']!) r['done']],
          [true, true, true, false],
        );
      },
    );

    test(
      'a later tick of the same occurrence replaces the earlier one',
      () async {
        await WidgetService.enqueue(
          const WidgetAction(taskId: 'a', day: '2026-12-18', done: true),
        );
        await WidgetService.enqueue(
          const WidgetAction(taskId: 'b', day: '2026-12-18', done: true),
        );
        await WidgetService.enqueue(
          const WidgetAction(taskId: 'a', day: '2026-12-18', done: false),
        );
        final q = await WidgetService.readQueue();
        expect(q.map((a) => (a.taskId, a.done)), [('b', true), ('a', false)]);
      },
    );

    test(
      'the app applies them: one-off completed, series per occurrence',
      () async {
        final once = makeTask('once', dueDate: '2026-12-18', id: 'once')
          ..notificationIds = [7];
        final gym = makeTask(
          'gym',
          dueDate: '2026-12-18',
          dueTime: '01:30',
          repeatType: 'daily',
          id: 'gym',
        );
        final undo = makeTask(
          'undo',
          dueDate: '2026-12-18',
          id: 'undo',
          completed: true,
        );
        for (final t in [once, gym, undo]) {
          await tdb.db.appendTask(t);
        }
        for (final a in const [
          WidgetAction(taskId: 'once', day: '2026-12-18', done: true),
          WidgetAction(taskId: 'gym', day: '2026-12-18', done: true),
          WidgetAction(taskId: 'undo', day: '2026-12-18', done: false),
          WidgetAction(taskId: 'deleted', day: '2026-12-18', done: true),
        ]) {
          await WidgetService.enqueue(a);
        }
        final cancelled = <String>[];
        final changed = await WidgetService.applyPendingActions(
          tdb.db,
          cancelReminders: (t) async => cancelled.add(t.id),
          nowUtc: now,
        );
        expect(changed.map((t) => t.id), ['once', 'gym', 'undo']);
        expect(once.completed, isTrue);
        expect(once.completedAt, isNot('none'));
        expect(cancelled, ['once']);
        expect(
          gym.completed,
          isFalse,
          reason: 'a series is never completed by one tick',
        );
        expect(RepeatSeries.isDoneOn(gym, DateTime(2026, 12, 18)), isTrue);
        expect(
          RepeatSeries.toWall(RepeatSeries.dueUtc(gym)!),
          DateTime(2026, 12, 19, 7, 0),
        );
        expect(undo.completed, isFalse);
        expect(tdb.db.remindersToReschedule, {'gym', 'undo'});
        expect(await WidgetService.readQueue(), isEmpty);

        // Saved, so they survive a restart.
        tdb.db.loadData();
        expect(
          tdb.db.toDoList.firstWhere((t) => t.id == 'once').completed,
          isTrue,
        );

        // Applying again changes nothing.
        expect(
          await WidgetService.applyPendingActions(tdb.db, nowUtc: now),
          isEmpty,
        );
      },
    );

    test(
      'a tick for an occurrence already in that state changes nothing',
      () async {
        final t = makeTask(
          'done',
          dueDate: '2026-12-18',
          id: 'x',
          completed: true,
        );
        await tdb.db.appendTask(t);
        await WidgetService.enqueue(
          const WidgetAction(taskId: 'x', day: '2026-12-18', done: true),
        );
        expect(
          await WidgetService.applyPendingActions(tdb.db, nowUtc: now),
          isEmpty,
        );
        expect(await WidgetService.readQueue(), isEmpty);
      },
    );

    test('Done on a reminder marks the task, or that occurrence of a series',
        () async {
      final once = makeTask('Call bank', dueDate: '2026-12-18', dueTime: '09:00', id: 'once');
      final walk = makeTask('Walk', dueDate: '2026-12-18', dueTime: '01:30', id: 'walk')
        ..rrule = 'FREQ=DAILY'
        ..repeatType = 'daily'
        ..seriesStart = '2026-12-10T01:30';
      for (final t in [once, walk]) {
        await tdb.db.appendTask(t);
      }
      // The payload's due: UTC values written with DateTime.toString().
      await WidgetService.enqueueDone('once', DateTime(2026, 12, 18, 9).toString());
      await WidgetService.enqueueDone('walk', DateTime(2026, 12, 18, 1, 30).toString());
      await WidgetService.enqueueDone('walk', DateTime(2026, 12, 18, 1, 30).toString());
      await WidgetService.enqueueDone('gone', DateTime(2026, 12, 18).toString());
      final cancelled = <String>[];
      final changed = await WidgetService.applyPendingActions(
        tdb.db,
        cancelReminders: (t) async => cancelled.add(t.id),
        nowUtc: now,
      );
      expect(changed.map((t) => t.id), ['once', 'walk']);
      expect(once.completed, isTrue);
      expect(cancelled, ['once']);
      expect(walk.completed, isFalse);
      // 01:30 UTC is 07:00 on the 18th in Colombo.
      expect(RepeatSeries.isDoneOn(walk, DateTime(2026, 12, 18)), isTrue);
      expect(jsonDecode(store.values[WidgetService.doneQueueKey]!), isEmpty);
      expect(await WidgetService.applyPendingActions(tdb.db, nowUtc: now), isEmpty);
    });

    test('a broken queue is ignored', () async {
      store.values[WidgetService.queueKey] = 'not json';
      expect(await WidgetService.readQueue(), isEmpty);
      store.values[WidgetService.queueKey] = jsonEncode([
        {'id': 'a'},
        {'id': 'b', 'day': '2026-12-18'},
      ]);
      expect((await WidgetService.readQueue()).map((a) => a.taskId), ['b']);
    });
  });

  group('links', () {
    test(
      'widgets, shortcuts and the tile open the app with todoapp:// links',
      () {
        expect(AppLink.parse(Uri.parse('todoapp://new')), isA<NewTaskLink>());
        expect(AppLink.parse(Uri.parse('todoapp://today')), isA<TodayLink>());
        final open = AppLink.parse(Uri.parse('todoapp://open?id=4b1f'));
        expect((open as OpenTaskLink).taskId, '4b1f');
        expect(AppLink.parse(Uri.parse('todoapp://open')), isNull);
        expect(
          AppLink.parse(Uri.parse('todoapp://toggle?id=a')),
          isNull,
          reason: 'ticks run in the background, never open the app',
        );
        expect(
          AppLink.parse(Uri()),
          isNull,
          reason: 'the widget header: just the app',
        );
        expect(AppLink.parse(Uri.parse('https://new')), isNull);
      },
    );
  });
}
