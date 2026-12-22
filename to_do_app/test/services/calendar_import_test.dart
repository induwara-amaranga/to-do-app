import 'package:device_calendar/device_calendar.dart' as dc;
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:to_do_app/services/calendar_import.dart';
import 'package:to_do_app/services/ics_reader.dart';
import 'package:to_do_app/sync/local_remote.dart';
import 'package:to_do_app/sync/merge.dart';
import 'package:to_do_app/sync/recurrence.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/sync/sync_models.dart';

import '../helpers/test_data.dart';

/// Importing calendar events and .ics files as tasks. Dates are relative to
/// the real clock: a new task's due date is worked out from "now".
void main() {
  initTestTimeZone(); // Asia/Colombo, UTC+5:30

  final nowWall = RepeatSeries.toWall(DateTime.now().toUtc());
  final today = DateTime(nowWall.year, nowWall.month, nowWall.day);
  DateTime day(int offset, [int h = 0, int m = 0]) =>
      DateTime(today.year, today.month, today.day + offset, h, m);
  String iso(DateTime wall) => RepeatSeries.isoMinute(RepeatSeries.fromWall(wall));
  DateTime wallOf(Fields f) =>
      RepeatSeries.toWall(RepeatSeries.parseIsoMinute(f['start'] as String?)!);

  Fields event(
    String title,
    DateTime startWall, {
    String rrule = '',
    String exdates = '',
  }) => {
    'title': title,
    'notes': '',
    'start': iso(startWall),
    'rrule': rrule,
    'exdates': exdates,
    'completed': false,
  };

  group('forImport', () {
    test('one-off events: from today on only', () {
      expect(CalendarImport.forImport(event('past', day(-1, 9))), isNull);
      expect(CalendarImport.forImport(event('earlier today', day(0, 0, 1))), isNotNull);
      expect(CalendarImport.forImport(event('later', day(3, 9))), isNotNull);
    });

    test('a series from long ago starts at its next occurrence', () {
      // Every day at 09:00 since 400 days ago.
      final f = CalendarImport.forImport(
        event('standup', day(-400, 9), rrule: 'FREQ=DAILY'),
      )!;
      expect(wallOf(f), day(0, 9));
      expect(f['rrule'], 'FREQ=DAILY');
    });

    test('a weekly series keeps its weekday when moved', () {
      final start = day(-70, 18); // ten weeks ago
      final f = CalendarImport.forImport(
        event('gym', start, rrule: 'FREQ=WEEKLY'),
      )!;
      final next = wallOf(f);
      expect(next.weekday, start.weekday);
      expect(next.isBefore(today), isFalse);
      expect(next.difference(today).inDays, lessThan(7));
      expect(RRule.tryParse(f['rrule'] as String)!.freq, Freq.weekly);
    });

    test('COUNT is reduced by the occurrences already past', () {
      // 10 daily occurrences, 4 of them before today.
      final f = CalendarImport.forImport(
        event('course', day(-4, 8), rrule: 'FREQ=DAILY;COUNT=10'),
      )!;
      expect(wallOf(f), day(0, 8));
      expect(f['rrule'], 'FREQ=DAILY;COUNT=6');
    });

    test('a series that is over is skipped', () {
      final until = dateKey(day(-2));
      expect(
        CalendarImport.forImport(
          event('old', day(-30, 8), rrule: 'FREQ=DAILY;UNTIL=$until'),
        ),
        isNull,
      );
      expect(
        CalendarImport.forImport(
          event('done', day(-30, 8), rrule: 'FREQ=DAILY;COUNT=5'),
        ),
        isNull,
      );
    });

    test('a removed next occurrence is skipped; past removals are dropped', () {
      final f = CalendarImport.forImport(
        event(
          'class',
          day(-10, 8),
          rrule: 'FREQ=DAILY',
          exdates: joinKeys([dateKey(day(-3)), dateKey(day(0)), dateKey(day(5))]),
        ),
      )!;
      expect(wallOf(f), day(1, 8), reason: "today's occurrence was removed");
      expect(f['exdates'], dateKey(day(5)));
    });
  });

  group('importEvents', () {
    late TestDb tdb;
    setUp(() async => tdb = await TestDb.open());
    tearDown(() => tdb.dispose());

    RemoteEvent ev(String id, Fields f, {String? marker}) =>
        RemoteEvent(id: id, fields: f, todoAppId: marker);

    test('a series becomes ONE repeating task with no missed occurrences', () async {
      final s = await CalendarImport.importEvents(
        tdb.db,
        [ev('s1', event('Standup', day(-200, 9), rrule: 'FREQ=WEEKLY;BYDAY=MO,WE,FR'))],
        source: 'google',
        calendarId: 'work',
      );
      expect(s.created, 1);
      final t = tdb.db.toDoList.single;
      expect(t.name, 'Standup');
      expect(t.rrule, 'FREQ=WEEKLY;BYDAY=MO,WE,FR');
      expect(RepeatSeries.isRepeating(t), isTrue);
      expect(RepeatSeries.missedCount(t), 0);
      expect(RepeatSeries.toWall(RepeatSeries.dueUtc(t)!).isBefore(today), isFalse);
      expect(t.source, 'google');
    });

    test('skips past events and the app\'s own events', () async {
      final s = await CalendarImport.importEvents(
        tdb.db,
        [
          ev('a', event('yesterday', day(-1, 9))),
          ev('b', event('mine', day(2, 9)), marker: 'some-task-id'),
          ev('c', event('tomorrow', day(1, 9))),
        ],
        source: 'outlook',
        calendarId: 'cal',
      );
      expect((s.created, s.past, s.ownEvents), (1, 1, 1));
      expect(tdb.db.toDoList.single.name, 'tomorrow');
    });

    test('importing again skips existing tasks and keeps their edits', () async {
      final events = [ev('x', event('Dentist', day(2, 15)))];
      await CalendarImport.importEvents(
        tdb.db, events, source: 'local', calendarId: 'phone');
      tdb.db.toDoList.single.priority = 'High';
      final again = await CalendarImport.importEvents(
        tdb.db, events, source: 'local', calendarId: 'phone');
      expect((again.created, again.alreadyImported), (0, 1));
      expect(tdb.db.toDoList.single.priority, 'High');

      // Deleted since: importing again brings it back.
      tdb.db.toDoList.clear();
      final third = await CalendarImport.importEvents(
        tdb.db, events, source: 'local', calendarId: 'phone');
      expect(third.created, 1);
    });

    test('tasks made by the old importer are not duplicated', () async {
      tdb.db.toDoList.add(
        makeTask('old copy')
          ..localCalendarId = 'cal'
          ..localEventId = 'e1',
      );
      final s = await CalendarImport.importEvents(
        tdb.db,
        [ev('e1', event('Review', day(1, 10)))],
        source: 'google',
        calendarId: 'cal',
      );
      expect(s.created, 0);
    });

    test('a due time is stored in UTC', () async {
      await CalendarImport.importEvents(
        tdb.db,
        [ev('t', event('Call', day(1, 10)))],
        source: 'google',
        calendarId: 'cal',
      );
      final t = tdb.db.toDoList.single;
      expect(t.dueTime, '04:30', reason: '10:00 in Colombo');
    });
  });

  group('IcsReader', () {
    test('reads rules, removed dates, zones, overrides and all-day events', () {
      final y = today.year + 1;
      final ics = [
        'BEGIN:VCALENDAR',
        'BEGIN:VEVENT',
        'UID:weekly-1',
        'SUMMARY:Team sync\\, weekly',
        'DESCRIPTION:Line one\\nLine two',
        'DTSTART;TZID=Asia/Colombo:${y}0105T093000',
        'RRULE:FREQ=WEEKLY;BYDAY=TU',
        'EXDATE;TZID=Asia/Colombo:${y}0112T093000',
        'BEGIN:VALARM',
        'DESCRIPTION:not the event',
        'END:VALARM',
        'END:VEVENT',
        // The 19th moved to Wednesday the 20th.
        'BEGIN:VEVENT',
        'UID:weekly-1',
        'RECURRENCE-ID;TZID=Asia/Colombo:${y}0119T093000',
        'DTSTART;TZID=Asia/Colombo:${y}0120T093000',
        'SUMMARY:Team sync (moved)',
        'END:VEVENT',
        // The 26th was cancelled.
        'BEGIN:VEVENT',
        'UID:weekly-1',
        'RECURRENCE-ID;TZID=Asia/Colombo:${y}0126T093000',
        'DTSTART;TZID=Asia/Colombo:${y}0126T093000',
        'STATUS:CANCELLED',
        'END:VEVENT',
        'BEGIN:VEVENT',
        'UID:bday',
        'SUMMARY:Amma\'s birthday',
        'DTSTART;VALUE=DATE:${y}0310',
        'RRULE:FREQ=YEARLY',
        'END:VEVENT',
        'BEGIN:VEVENT',
        'UID:utc',
        'SUMMARY:Long title that is ',
        ' folded',
        'DTSTART:${y}0401T040000Z',
        'END:VEVENT',
        'END:VCALENDAR',
      ].join('\r\n');

      final events = {for (final e in IcsReader.parse(ics)) e.id: e.fields};
      expect(events.keys, hasLength(4));

      final weekly = events['weekly-1']!;
      expect(weekly['title'], 'Team sync, weekly');
      expect(weekly['notes'], 'Line one\nLine two');
      expect(wallOf(weekly), DateTime(y, 1, 5, 9, 30));
      expect(weekly['rrule'], 'FREQ=WEEKLY');
      expect(
        splitKeys(weekly['exdates'] as String),
        {'${y}0112', '${y}0119', '${y}0126'},
      );

      final moved = events['weekly-1@${y}0119T093000']!;
      expect(moved['title'], 'Team sync (moved)');
      expect(wallOf(moved), DateTime(y, 1, 20, 9, 30));
      expect(moved['rrule'], '');

      final bday = events['bday']!;
      expect(wallOf(bday), DateTime(y, 3, 10), reason: 'all day: 00:00 local');
      expect(bday['rrule'], 'FREQ=YEARLY');

      final utc = events['utc']!;
      expect(utc['title'], 'Long title that is folded');
      expect(wallOf(utc), DateTime(y, 4, 1, 9, 30));
    });

    test('an unsupported rule is read as a one-off', () {
      final y = today.year + 1;
      final events = IcsReader.parse(
        'BEGIN:VEVENT\nUID:h\nSUMMARY:Hourly\nDTSTART:${y}0101T000000Z\n'
        'RRULE:FREQ=HOURLY\nEND:VEVENT\n',
      );
      expect(events.single.fields['rrule'], '');
    });
  });

  group('device calendar grouping', () {
    dc.Event occ(String id, DateTime wall, {dc.RecurrenceRule? rule, bool allDay = false}) =>
        dc.Event(
          'cal',
          eventId: id,
          title: 'Piano',
          start: tz.TZDateTime.from(RepeatSeries.fromWall(wall), tz.local),
          end: tz.TZDateTime.from(
            RepeatSeries.fromWall(wall.add(const Duration(hours: 1))),
            tz.local,
          ),
          recurrenceRule: rule,
          allDay: allDay,
        );

    test('occurrences become one series; a missing one is a removed date', () {
      final rule = dc.RecurrenceRule(dc.RecurrenceFrequency.Daily, totalOccurrences: 30);
      final list = [
        for (final o in [1, 2, 4]) occ('p', day(o, 17), rule: rule),
      ];
      final out = LocalRemote.groupForImport(
        list,
        todayWall: today,
        endWall: day(5),
      );
      final f = out.single.fields;
      expect(wallOf(f), day(1, 17));
      expect(splitKeys(f['exdates'] as String), {dateKey(day(3))});
      expect(
        f['rrule'],
        'FREQ=DAILY;UNTIL=${dateKey(day(4))}',
        reason: 'COUNT counted from an unknown start becomes UNTIL',
      );
    });

    test('an all-day event starts at 00:00 in the user\'s zone', () {
      // Android stores all-day events at 00:00 UTC on their date.
      final d = day(2);
      final e = dc.Event(
        'cal',
        eventId: 'h',
        title: 'Holiday',
        start: tz.TZDateTime.utc(d.year, d.month, d.day),
        end: tz.TZDateTime.utc(d.year, d.month, d.day + 1),
        allDay: true,
      );
      final out = LocalRemote.groupForImport([e], todayWall: today, endWall: day(10));
      expect(wallOf(out.single.fields), d);
    });
  });
}
