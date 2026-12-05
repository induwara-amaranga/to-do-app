import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/services/quick_add_parser.dart';

void main() {
  // Wednesday 2 December 2026, 10:00.
  final now = DateTime(2026, 12, 2, 10, 0);
  QuickAddResult p(String s) => QuickAddParser.parse(s, now: now);
  DateTime d(int m, int day, [int y = 2026]) => DateTime(y, m, day);

  test('the fixed "now" is a Wednesday', () => expect(now.weekday, DateTime.wednesday));

  group('repeat', () {
    test('every Mon and Wed 7pm', () {
      final r = p('Gym every Mon and Wed 7pm');
      expect(r.title, 'Gym');
      expect(r.rule.toString(), 'FREQ=WEEKLY;BYDAY=MO,WE');
      expect((r.hour, r.minute), (19, 0));
      expect(r.date, d(12, 2)); // today is a Wednesday and 19:00 is still ahead
    });

    test('a listed day whose time has passed today starts on the next one', () {
      final r = p('Standup every monday, wednesday and friday at 9am');
      expect(r.title, 'Standup');
      expect(r.rule.toString(), 'FREQ=WEEKLY;BYDAY=MO,WE,FR');
      expect(r.date, d(12, 4)); // Wed 09:00 has passed → Friday
    });

    test('simple and interval rules', () {
      expect(p('Water plants every day').rule.toString(), 'FREQ=DAILY');
      expect(p('Water plants daily').rule.toString(), 'FREQ=DAILY');
      expect(p('Review every 2 weeks').rule.toString(), 'FREQ=WEEKLY;INTERVAL=2');
      expect(p('Bins every other week').rule.toString(), 'FREQ=WEEKLY;INTERVAL=2');
      expect(p('Haircut every 6 weeks').rule.toString(), 'FREQ=WEEKLY;INTERVAL=6');
      expect(p('Backup monthly').rule.toString(), 'FREQ=MONTHLY');
      expect(p('Renew licence yearly').rule.toString(), 'FREQ=YEARLY');
      expect(p('Run weekdays 6am').rule.toString(), 'FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR');
      expect(p('Brunch every weekend').rule.toString(), 'FREQ=WEEKLY;BYDAY=SA,SU');
    });

    test('plural days mean every week', () {
      final r = p('Piano lessons tuesdays and thursdays 5pm');
      expect(r.title, 'Piano lessons');
      expect(r.rule.toString(), 'FREQ=WEEKLY;BYDAY=TU,TH');
      expect(r.date, d(12, 3));
    });

    test('monthly on a day', () {
      final r = p('Pay rent every month on the 1st');
      expect(r.title, 'Pay rent');
      expect(r.rule.toString(), 'FREQ=MONTHLY;BYMONTHDAY=1');
      expect(r.date, d(1, 1, 2027));
    });

    test('every morning is daily at 9', () {
      final r = p('Meditate every morning');
      expect(r.title, 'Meditate');
      expect(r.rule.toString(), 'FREQ=DAILY');
      expect((r.hour, r.minute), (9, 0));
      expect(r.date, d(12, 3)); // 09:00 today has passed
    });
  });

  group('dates', () {
    test('relative days', () {
      expect(p('Call mom today').date, d(12, 2));
      expect(p('Call mom tomorrow').date, d(12, 3));
      expect(p('Call mom tmrw').title, 'Call mom');
      expect(p('Call mom the day after tomorrow').date, d(12, 4));
      expect(p('Dentist in 3 days').date, d(12, 5));
      expect(p('Dentist in a week').date, d(12, 9));
      expect(p('Dentist in 2 months').date, d(2, 2, 2027));
      expect(p('Plan trip next week').date, d(12, 9));
    });

    test('weekdays', () {
      expect(p('Report friday').date, d(12, 4));
      expect(p('Report on fri').date, d(12, 4));
      expect(p('Report next monday').date, d(12, 7));
      expect(p('Report wednesday').date, d(12, 9), reason: 'today is Wednesday: the next one');
      expect(p('Report this wednesday').date, d(12, 2));
    });

    test('month dates roll into next year once passed', () {
      expect(p('Party dec 24').date, d(12, 24));
      expect(p('Party 24th december').date, d(12, 24));
      expect(p('Party on the 24th of December').title, 'Party');
      expect(p('Tax return april 30').date, d(4, 30, 2027));
      expect(p('Exam 2027-01-15').date, d(1, 15, 2027));
      expect(p('Pay bill on the 15th').date, d(12, 15));
    });
  });

  group('times', () {
    test('formats', () {
      expect((p('Call 7pm').hour, p('Call 7pm').minute), (19, 0));
      expect((p('Call 7:30 pm').hour, p('Call 7:30 pm').minute), (19, 30));
      expect((p('Call 12am').hour, p('Call 12am').minute), (0, 0));
      expect((p('Call 12pm').hour, p('Call 12pm').minute), (12, 0));
      expect((p('Call at 19:45').hour, p('Call at 19:45').minute), (19, 45));
      expect(p('Call at 3').hour, 15);
      expect(p('Call at 8').hour, 8);
      expect(p('Lunch at noon').hour, 12);
      expect(p('Lunch at noon').title, 'Lunch');
    });

    test('a time alone is today, or tomorrow once passed', () {
      expect(p('Call 7pm').date, d(12, 2));
      expect(p('Call 8am').date, d(12, 3));
    });

    test('tonight and parts of the day', () {
      final r = p('Movie tonight');
      expect(r.title, 'Movie');
      expect(r.date, d(12, 2));
      expect(r.hour, 20);
      final m = p('Gym tomorrow morning');
      expect(m.title, 'Gym');
      expect(m.date, d(12, 3));
      expect(m.hour, 9);
    });
  });

  group('leaves the title alone when it should', () {
    test('plain text is not understood', () {
      final r = p('Buy milk');
      expect(r.understood, isFalse);
      expect(r.title, 'Buy milk');
    });

    test('a weekday name anywhere is read as a date', () {
      final r = p('Sunday school notes');
      expect(r.date, d(12, 6));
      expect(r.title, 'school notes');
    });

    test('numbers that are not dates or times stay', () {
      expect(p('Buy 2 books').understood, isFalse);
      expect(p('Read chapter 7').understood, isFalse);
      expect(p('Pay 3 bills monthly').title, 'Pay 3 bills');
      expect(p('Saturn V model').understood, isFalse);
      expect(p('Version 2.50 release').understood, isFalse);
    });

    test('case is kept', () {
      expect(p('Email Dr. Silva tomorrow 3pm').title, 'Email Dr. Silva');
    });
  });
}
