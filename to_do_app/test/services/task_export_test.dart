import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/models/sub_task.dart';
import 'package:to_do_app/services/task_export.dart';

import '../helpers/test_data.dart';

void main() {
  // Asia/Colombo is UTC+5:30, no daylight saving.
  setUpAll(() => initTestTimeZone());

  group('CSV', () {
    test('header, local times, and one row per task', () {
      final t = makeTask('Gym', dueDate: '2026-12-10', dueTime: '01:00', priority: 'High')
        ..rrule = 'FREQ=WEEKLY;BYDAY=TH'
        ..reminderAmount = 10
        ..reminderType = 'minutes'
        ..subtasks = [SubTask(name: 'shoes', completed: true), SubTask(name: 'water')];
      final csv = TaskExport.toCsv([t, makeTask('No date', dueDate: null, dueTime: null)]);
      expect(csv.startsWith('﻿'), isTrue);
      final lines = csv.substring(1).trim().split('\r\n');
      expect(lines, hasLength(3));
      expect(lines[0], TaskExport.csvHeader.join(','));
      expect(
        lines[1],
        'Gym,No,2026-12-10,06:30,None,High,No,FREQ=WEEKLY;BYDAY=TH,'
        '10 minutes before,,[x] shoes; [ ] water,2025-01-01 13:30,',
      );
      expect(lines[2], startsWith('No date,No,,,'));
    });

    test('quotes commas, quotes and new lines; defuses formulas', () {
      final t = makeTask('Buy "milk", eggs')..note = 'line1\nline2';
      final t2 = makeTask('=HYPERLINK("x")');
      final csv = TaskExport.toCsv([t, t2]);
      expect(csv, contains('"Buy ""milk"", eggs"'));
      expect(csv, contains('"line1\nline2"'));
      expect(csv, contains('"\'=HYPERLINK(""x"")"'));
    });
  });

  group('ICS', () {
    final now = DateTime.utc(2026, 12, 10, 12);

    test('one event per dated task, UTC times, escaped text', () {
      final t = makeTask('Call; mum, now', id: 'abc', dueDate: '2026-12-11', dueTime: '04:30',
          category: 'Personal')
        ..note = 'about\nweekend';
      final r = TaskExport.build(
        ExportFormat.ics,
        [t, makeTask('Undated', dueDate: null, dueTime: null)],
        nowUtc: now,
      );
      expect(r.count, 1);
      expect(r.skipped, 1);
      final lines = r.text.split('\r\n');
      expect(lines.first, 'BEGIN:VCALENDAR');
      expect(lines, contains('UID:abc@todo-app'));
      expect(lines, contains('DTSTART:20261211T043000Z'));
      expect(lines, contains('DTEND:20261211T050000Z'));
      expect(lines, contains('DTSTAMP:20261210T120000Z'));
      expect(lines, contains('SUMMARY:Call\\; mum\\, now'));
      expect(lines, contains('DESCRIPTION:about\\nweekend'));
      expect(lines, contains('CATEGORIES:Personal'));
      expect(lines, contains('PRIORITY:5'));
      expect(r.text.trim().endsWith('END:VCALENDAR'), isTrue);
    });

    test('repeating task: series start, RRULE with UTC UNTIL, EXDATEs', () {
      final t = makeTask('Gym', dueDate: '2026-12-14', dueTime: '01:00')
        ..rrule = 'FREQ=DAILY;UNTIL=20261231'
        ..seriesStart = '2026-12-07T01:00'
        ..exDates = ['20261209'];
      final lines = TaskExport.build(ExportFormat.ics, [t], nowUtc: now).text.split('\r\n');
      expect(lines, contains('DTSTART:20261207T010000Z'));
      // 31 Dec 23:59 in Colombo = 18:29 UTC.
      expect(lines, contains('RRULE:FREQ=DAILY;UNTIL=20261231T182900Z'));
      // 9 Dec at the series' local time (06:30) = 01:00 UTC.
      expect(lines, contains('EXDATE:20261209T010000Z'));
    });

    test('long lines are folded at 75 bytes without splitting characters', () {
      final t = makeTask('සිංහල ' * 30);
      final text = TaskExport.build(ExportFormat.ics, [t], nowUtc: now).text;
      for (final line in text.split('\r\n')) {
        expect(utf8Length(line), lessThanOrEqualTo(75), reason: line);
      }
      final unfolded = text.replaceAll('\r\n ', '');
      expect(unfolded, contains('SUMMARY:${('සිංහල ' * 30).trim()}'));
    });
  });
}

int utf8Length(String s) => s.runes.fold(
  0,
  (n, r) => n + (r < 0x80 ? 1 : r < 0x800 ? 2 : r < 0x10000 ? 3 : 4),
);
