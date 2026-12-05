import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/sync/recurrence.dart';

void main() {
  List<String> keys(RRule r, DateTime start, int n) =>
      r.occurrences(start).take(n).map(dateKey).toList();

  group('RRule parsing', () {
    test('round-trips canonical text', () {
      for (final s in [
        'FREQ=DAILY',
        'FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,WE',
        'FREQ=MONTHLY;BYDAY=-1FR',
        'FREQ=MONTHLY;BYMONTHDAY=15;COUNT=10',
        'FREQ=YEARLY;UNTIL=20301231',
      ]) {
        expect(RRule.tryParse(s).toString(), s);
      }
    });

    test('accepts RRULE: prefix, lower case and UNTIL with time', () {
      expect(RRule.tryParse('RRULE:freq=weekly;byday=we,mo').toString(),
          'FREQ=WEEKLY;BYDAY=MO,WE');
      expect(RRule.tryParse('FREQ=DAILY;UNTIL=20261231T235959Z')!.until,
          DateTime(2026, 12, 31));
    });

    test('rejects unsupported frequencies', () {
      expect(RRule.tryParse('FREQ=HOURLY'), isNull);
      expect(RRule.tryParse(''), isNull);
    });

    test('legacy repeat types', () {
      expect(RRule.fromRepeatType('weekly').toString(), 'FREQ=WEEKLY');
      expect(RRule.fromRepeatType('none'), isNull);
    });
  });

  group('occurrences', () {
    test('daily with interval and count', () {
      final r = RRule.tryParse('FREQ=DAILY;INTERVAL=2;COUNT=3')!;
      expect(keys(r, DateTime(2026, 12, 30, 9), 10),
          ['20261230', '20270101', '20270103']);
    });

    test('weekly on several days starts at the start date', () {
      final r = RRule.tryParse('FREQ=WEEKLY;BYDAY=MO,WE,FR')!;
      // 2026-12-02 is a Wednesday.
      expect(keys(r, DateTime(2026, 12, 2, 6, 30), 4),
          ['20261202', '20261204', '20261207', '20261209']);
    });

    test('monthly on the 31st skips short months', () {
      final r = RRule.tryParse('FREQ=MONTHLY')!;
      expect(keys(r, DateTime(2027, 1, 31), 3), ['20270131', '20270331', '20270531']);
    });

    test('yearly on 29 Feb only in leap years', () {
      final r = RRule.tryParse('FREQ=YEARLY')!;
      expect(keys(r, DateTime(2028, 2, 29), 2), ['20280229', '20320229']);
    });

    test('monthly nth and last weekday', () {
      expect(keys(RRule.tryParse('FREQ=MONTHLY;BYDAY=2TU')!, DateTime(2026, 12, 8), 2),
          ['20261208', '20270112']);
      expect(keys(RRule.tryParse('FREQ=MONTHLY;BYDAY=-1FR')!, DateTime(2026, 12, 25), 2),
          ['20261225', '20270129']);
    });

    test('until is inclusive', () {
      final r = RRule.tryParse('FREQ=DAILY;UNTIL=20261203')!;
      expect(keys(r, DateTime(2026, 12, 1, 23, 30), 10),
          ['20261201', '20261202', '20261203']);
    });

    test('keeps the time of day', () {
      final o = RRule.tryParse('FREQ=WEEKLY')!.occurrences(DateTime(2026, 12, 1, 7, 45)).elementAt(3);
      expect([o.hour, o.minute], [7, 45]);
    });
  });

  group('normalizedFor', () {
    test('drops parts implied by the start', () {
      final start = DateTime(2026, 12, 7); // Monday
      expect(RRule.tryParse('FREQ=WEEKLY;BYDAY=MO')!.normalizedFor(start).toString(), 'FREQ=WEEKLY');
      expect(RRule.tryParse('FREQ=MONTHLY;BYMONTHDAY=7')!.normalizedFor(start).toString(), 'FREQ=MONTHLY');
      expect(RRule.tryParse('FREQ=WEEKLY;BYDAY=MO,TU')!.normalizedFor(start).toString(),
          'FREQ=WEEKLY;BYDAY=MO,TU');
    });
  });

  group('describe', () {
    final start = DateTime(2026, 12, 7, 6, 30);
    test('reads naturally', () {
      expect(RRule.tryParse('FREQ=DAILY')!.describe(start), 'Daily');
      expect(RRule.tryParse('FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR')!.describe(start), 'Every weekday');
      expect(RRule.tryParse('FREQ=WEEKLY;INTERVAL=2;BYDAY=TU')!.describe(start), 'Every 2 weeks on Tue');
      expect(RRule.tryParse('FREQ=MONTHLY;BYDAY=-1FR')!.describe(start), 'Monthly on the last Fri');
      expect(RRule.tryParse('FREQ=DAILY;COUNT=5')!.describe(start), 'Daily, 5 times');
      expect(RRule.tryParse('FREQ=YEARLY')!.describe(start), 'Yearly on 7 Dec');
    });
  });
}
