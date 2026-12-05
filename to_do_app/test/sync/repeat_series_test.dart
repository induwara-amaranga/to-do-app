import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/sync/recurrence.dart';
import 'package:to_do_app/sync/repeat_series.dart';

import '../helpers/test_data.dart';

void main() {
  setUpAll(() => initTestTimeZone('Asia/Colombo')); // UTC+5:30

  // 2026-12-07 is a Monday. 00:30 UTC = 06:00 in Colombo.
  final now = DateTime.utc(2026, 12, 9, 4); // Wed 09:30 local

  test('weekly rule is evaluated on local weekdays, not UTC ones', () {
    // 05:00 Monday in Colombo is 23:30 Sunday UTC.
    final t = makeTask('Run', dueDate: '2026-12-06', dueTime: '23:30')
      ..rrule = 'FREQ=WEEKLY;BYDAY=MO';
    expect(RepeatSeries.occursOn(t, DateTime(2026, 12, 7)), isTrue);
    expect(RepeatSeries.occursOn(t, DateTime(2026, 12, 6)), isFalse);
    expect(RepeatSeries.occursOn(t, DateTime(2026, 12, 14)), isTrue);
  });

  test('completing rolls the same task forward, no copies', () {
    final t = makeTask('Gym', dueDate: '2026-12-09', dueTime: '00:30')
      ..rrule = 'FREQ=WEEKLY;BYDAY=MO,WE,FR';
    final moved = RepeatSeries.completeOccurrence(t, nowUtc: now);
    expect(moved, isTrue);
    expect(t.doneDates, ['20261209']);
    expect(t.dueDate, '2026-12-11'); // Friday
    expect(t.completed, isFalse);
    expect(t.seriesStart, '2026-12-09T00:30');
  });

  test('completing an overdue series skips past missed days to today', () {
    final t = makeTask('Water', dueDate: '2026-12-01', dueTime: '00:30')
      ..rrule = 'FREQ=DAILY';
    RepeatSeries.completeOccurrence(t, nowUtc: now);
    expect(t.dueDate, '2026-12-09');
    expect(RepeatSeries.missedCount(t, nowUtc: now), 7); // 2nd..8th
    final dots = RepeatSeries.recent(t, n: 3, nowUtc: now);
    expect(dots, [OccurrenceStatus.missed, OccurrenceStatus.missed, OccurrenceStatus.pending]);
  });

  test('missed count and streak', () {
    final t = makeTask('Read', dueDate: '2026-12-05', dueTime: '00:30')
      ..rrule = 'FREQ=DAILY'
      ..seriesStart = '2026-12-03T00:30'
      ..doneDates = ['20261203', '20261204'];
    expect(RepeatSeries.missedCount(t, nowUtc: now), 4); // 5,6,7,8
    expect(RepeatSeries.streak(t, nowUtc: now), 0);
    t.doneDates.addAll(['20261205', '20261206', '20261207', '20261208']);
    expect(RepeatSeries.streak(t, nowUtc: now), 6);
  });

  test('a finished series completes the task', () {
    final t = makeTask('Course', dueDate: '2026-12-09', dueTime: '00:30')
      ..rrule = 'FREQ=DAILY;COUNT=1';
    RepeatSeries.completeOccurrence(t, nowUtc: now);
    expect(t.completed, isTrue);
  });

  test('skip removes one occurrence and moves on', () {
    final t = makeTask('Standup', dueDate: '2026-12-09', dueTime: '00:30')
      ..rrule = 'FREQ=DAILY';
    RepeatSeries.skipOccurrence(t, nowUtc: now);
    expect(t.exDates, ['20261209']);
    expect(t.dueDate, '2026-12-10');
    expect(RepeatSeries.occursOn(t, DateTime(2026, 12, 9)), isFalse);
  });

  test('end before cuts the series with UNTIL', () {
    final t = makeTask('Class', dueDate: '2026-12-09', dueTime: '00:30')
      ..rrule = 'FREQ=DAILY';
    RepeatSeries.endBefore(t, DateTime(2026, 12, 12));
    expect(RRule.tryParse(t.rrule)!.until, DateTime(2026, 12, 11));
    expect(RepeatSeries.occursOn(t, DateTime(2026, 12, 12)), isFalse);
  });

  test('catch-up moves an overdue series to today without marking it done', () {
    final t = makeTask('Pills', dueDate: '2026-12-05', dueTime: '00:30')
      ..rrule = 'FREQ=DAILY';
    expect(RepeatSeries.catchUp(t, nowUtc: now), isTrue);
    expect(t.dueDate, '2026-12-09');
    expect(t.doneDates, isEmpty);
    expect(t.seriesStart, '2026-12-05T00:30');
    expect(RepeatSeries.missedCount(t, nowUtc: now), 4);
  });

  test('legacy repeatType works without an rrule', () {
    final t = makeTask('Old', dueDate: '2026-12-09', dueTime: '00:30', repeatType: 'weekly');
    expect(RepeatSeries.isRepeating(t), isTrue);
    expect(RepeatSeries.describe(t), 'Weekly on Wed');
  });
}
