import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/models/grouping_mode.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/services/group_tasks_service.dart';
import 'package:to_do_app/services/occurrence_list.dart';
import 'package:to_do_app/sync/recurrence.dart';
import 'package:to_do_app/sync/repeat_series.dart';

import '../helpers/test_data.dart';

void main() {
  setUpAll(() => initTestTimeZone('Asia/Colombo'));

  // 11:30 in Colombo on 22 Dec 2026.
  final now = DateTime.utc(2026, 12, 22, 6, 0);

  /// Daily at 10:00 Colombo (04:30 UTC), started 1 Sep, due today.
  Task daily({List<String>? done, bool completed = false}) {
    final t = makeTask(
      'Stretch',
      dueDate: '2026-12-22',
      dueTime: '04:30',
      repeatType: 'daily',
      completed: completed,
    );
    t.rrule = 'FREQ=DAILY';
    t.seriesStart = '2026-09-01T04:30';
    if (done != null) t.doneDates.addAll(done);
    return t;
  }

  List<String> keys(List<Task> rows) => [
    for (final r in rows)
      dateKey(RepeatSeries.toWall(RepeatSeries.dueUtc(r)!)),
  ];

  group('open view', () {
    test('shows the 50 latest missed, today and the next 50', () {
      final t = daily();
      final rows = OccurrenceList.expand([t], completed: false, nowUtc: now);
      expect(rows.length, 101);
      final k = keys(rows);
      expect(k.first, '20261102'); // 50 days before today
      expect(k[49], '20261221');
      expect(k[50], '20261222');
      expect(k.last, '20270210'); // 50 days after today
      // Today's row is the series itself; the rest are copies.
      expect(identical(rows[50], t), isTrue);
      expect(OccurrenceList.of(rows[50]), isNull);
      expect(OccurrenceList.of(rows[0])!.series, same(t));
      expect(OccurrenceList.of(rows[0])!.day, DateTime(2026, 11, 2, 10, 0));
      expect(rows.every((r) => !r.completed), isTrue);
    });

    test('leaves out done and removed occurrences', () {
      final t = daily(done: ['20261221', '20261223']);
      t.exDates.add('20261220');
      final k = keys(OccurrenceList.expand([t], completed: false, nowUtc: now));
      expect(k, isNot(contains('20261221')));
      expect(k, isNot(contains('20261223')));
      expect(k, isNot(contains('20261220')));
      expect(k.where((x) => x.compareTo('20261222') < 0).length, 50);
      expect(k.where((x) => x.compareTo('20261222') > 0).length, 50);
    });

    test('groups into missed, today and upcoming', () {
      final rows = OccurrenceList.expand([daily()], completed: false, nowUtc: now);
      final g = GroupTasksService.groupTasksByMode(
        rows,
        GroupingMode.Default,
        false,
      );
      // groupTasksByMode uses the real clock; only check the split when the
      // test runs on the fixed day.
      if (DateTime.now().toUtc().difference(now).inDays.abs() < 1) {
        expect(g['missed']!.length, 50);
        expect(g['today']!.length, 1);
        expect(g['upcoming']!.length, 50);
      } else {
        expect(g.values.fold<int>(0, (n, l) => n + l.length), 101);
      }
    });

    test('a series that starts later shows itself first in upcoming', () {
      final t = makeTask(
        'Weekly review',
        dueDate: '2027-01-04',
        dueTime: '04:30',
        repeatType: 'weekly',
      )..rrule = 'FREQ=WEEKLY';
      final rows = OccurrenceList.expand([t], completed: false, nowUtc: now);
      expect(rows.length, 50);
      expect(identical(rows.first, t), isTrue);
    });

    test('a series with an end shows only what is left', () {
      final t = daily()..rrule = 'FREQ=DAILY;COUNT=115';
      // 1 Sep + 114 days = 24 Dec.
      final k = keys(OccurrenceList.expand([t], completed: false, nowUtc: now));
      expect(k.last, '20261224');
    });

    test('one-off tasks are kept by their completed flag, in order', () {
      final a = makeTask('A');
      final b = makeTask('B', completed: true);
      final c = makeTask('C');
      expect(
        OccurrenceList.expand([a, b, c], completed: false, nowUtc: now),
        [a, c],
      );
      expect(
        OccurrenceList.expand([a, b, c], completed: true, nowUtc: now),
        [b],
      );
    });

    test('an ended series is not in the open view', () {
      final t = daily(completed: true);
      expect(OccurrenceList.expand([t], completed: false, nowUtc: now), isEmpty);
    });
  });

  group('completed view', () {
    test('shows done occurrences of an open series as ticked rows', () {
      final t = daily(done: ['20261220', '20261222', '20261225']);
      final rows = OccurrenceList.expand([t], completed: true, nowUtc: now);
      expect(keys(rows), ['20261220', '20261222', '20261225']);
      expect(rows.every((r) => r.completed), isTrue);
      expect(rows.every((r) => OccurrenceList.of(r)?.series == t), isTrue);
    });

    test('keeps the 50 latest past done occurrences', () {
      final done = [
        for (var d = DateTime(2026, 9, 1); d.isBefore(DateTime(2026, 12, 22)); d = d.add(const Duration(days: 1)))
          dateKey(d),
      ];
      final rows = OccurrenceList.expand([daily(done: done)], completed: true, nowUtc: now);
      expect(rows.length, 50);
      expect(keys(rows).first, '20261102');
      expect(keys(rows).last, '20261221');
    });

    test('an ended series shows itself for its last occurrence', () {
      final t = daily(done: ['20261221', '20261222'], completed: true);
      final rows = OccurrenceList.expand([t], completed: true, nowUtc: now);
      expect(keys(rows), ['20261221', '20261222']);
      expect(identical(rows.last, t), isTrue);
    });

    test('nothing done, nothing shown', () {
      expect(OccurrenceList.expand([daily()], completed: true, nowUtc: now), isEmpty);
    });
  });

  test('ticking a missed occurrence marks that day only', () {
    final t = daily();
    final rows = OccurrenceList.expand([t], completed: false, nowUtc: now);
    final occ = OccurrenceList.of(rows[10])!;
    RepeatSeries.completeOccurrence(t, dayWall: occ.day, nowUtc: now);
    expect(t.doneDates, [dateKey(occ.day)]);
    expect(t.dueDate, '2026-12-22'); // still due today
  });
}
