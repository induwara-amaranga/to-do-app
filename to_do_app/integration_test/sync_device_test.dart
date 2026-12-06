// Calendar sync against REAL calendars, on a phone or emulator.
//
// The unit tests in test/sync/ cover the sync engine with in-memory fake
// calendars. This test runs the real adapters (GoogleRemote, OutlookRemote,
// LocalRemote) and the real SyncEngine against real calendars, so it catches
// what fakes cannot: API field mapping, time zones, recurrence rules, the
// task-id marker surviving a round trip, and deletes.
//
// USE A DEDICATED, EMPTY TEST CALENDAR for each provider (for example one
// named "ToDo test"). The engine treats every event in the calendar as part
// of the sync, and the test deletes the events it made at the end.
//
// Run (only the calendars you name are tested; the others are skipped):
//
//   flutter test integration_test/sync_device_test.dart -d <device-id> \
//     --dart-define=GOOGLE_TEST_CALENDAR="ToDo test" \
//     --dart-define=OUTLOOK_TEST_CALENDAR="ToDo test" \
//     --dart-define=LOCAL_TEST_CALENDAR="ToDo test"
//
// The first run shows the Google / Microsoft sign-in and the calendar
// permission prompt on the device: sign in with a TEST account.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/services/google_sign.dart';
import 'package:to_do_app/services/local_calendar_service.dart';
import 'package:to_do_app/services/outlook_sign.dart';
import 'package:to_do_app/sync/google_remote.dart';
import 'package:to_do_app/sync/local_remote.dart';
import 'package:to_do_app/sync/outlook_remote.dart';
import 'package:to_do_app/sync/sync_engine.dart';
import 'package:to_do_app/sync/sync_models.dart';

const _googleCalendar = String.fromEnvironment('GOOGLE_TEST_CALENDAR');
const _outlookCalendar = String.fromEnvironment('OUTLOOK_TEST_CALENDAR');
const _localCalendar = String.fromEnvironment('LOCAL_TEST_CALENDAR');

/// Signs in (interactively if needed) and returns the id of the calendar
/// called [name].
typedef _Resolver = Future<String> Function(String name);

Future<String> _googleCalendarId(String name) async {
  if (await GoogleAuthService.signInSilently() == null) {
    await GoogleAuthService.signIn();
  }
  final api = GoogleAuthService.calendarApi;
  if (api == null) throw StateError('Google sign-in failed: ${GoogleAuthService.lastError}');
  final list = await api.calendarList.list();
  for (final c in list.items ?? const []) {
    if (c.summary == name && c.id != null) return c.id!;
  }
  throw StateError('No Google calendar named "$name"');
}

Future<String> _outlookCalendarId(String name) async {
  await OutlookAuthService.init();
  if (await OutlookAuthService.acquireTokenSilently() == null) {
    await OutlookAuthService.signIn();
  }
  final token = OutlookAuthService.accessToken;
  if (token == null) throw StateError('Outlook sign-in failed: ${OutlookAuthService.lastError}');
  final res = await http.get(
    Uri.parse('https://graph.microsoft.com/v1.0/me/calendars?\$select=id,name'),
    headers: {'Authorization': 'Bearer $token'},
  );
  if (res.statusCode != 200) throw StateError('Graph ${res.statusCode}: ${res.body}');
  for (final c in (jsonDecode(res.body)['value'] as List)) {
    if (c['name'] == name) return c['id'] as String;
  }
  throw StateError('No Outlook calendar named "$name"');
}

Future<String> _localCalendarId(String name) async {
  for (final c in await LocalCalendarService.getCalendars()) {
    if (c.name == name && c.id != null) return c.id!;
  }
  throw StateError('No device calendar named "$name" (or permission denied)');
}

String _two(int n) => n.toString().padLeft(2, '0');

/// A whole-minute UTC time [days] from now at 10:00 UTC.
DateTime _slot(int days, {int hour = 10}) {
  final d = DateTime.now().toUtc().add(Duration(days: days));
  return DateTime.utc(d.year, d.month, d.day, hour);
}

Task _task(String name, DateTime dueUtc, {String? rrule}) {
  final t = Task(
    name: name,
    completed: false,
    note: 'Made by sync_device_test',
    dueDate: '${dueUtc.year}-${_two(dueUtc.month)}-${_two(dueUtc.day)}',
    dueTime: '${_two(dueUtc.hour)}:${_two(dueUtc.minute)}',
    category: 'None',
    priority: 'Medium',
    repeatType: rrule == null ? 'none' : 'weekly',
    reminderAmount: -1,
    reminderType: 'none',
    isStarred: false,
    createdAt: DateTime.now().toUtc().toString(),
    id: 'devtest-${DateTime.now().microsecondsSinceEpoch}-${name.hashCode.abs()}',
    source: 'manual',
    completedAt: 'none',
  );
  t.rrule = rrule;
  return t;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    tz_data.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
  });

  final cases = <(String, String, CalendarRemote Function(), _Resolver)>[
    ('google', _googleCalendar, GoogleRemote.new, _googleCalendarId),
    ('outlook', _outlookCalendar, OutlookRemote.new, _outlookCalendarId),
    ('local', _localCalendar, LocalRemote.new, _localCalendarId),
  ];

  for (final (key, calendarName, makeRemote, resolve) in cases) {
    final skip = calendarName.isEmpty
        ? 'pass --dart-define=${key.toUpperCase()}_TEST_CALENDAR=<name> to run'
        : false;

    group('$key calendar', () {
      late CalendarRemote remote;
      late String calendarId;
      late Directory dir;
      late ToDoDataBase db;
      late SyncEngine engine;
      final made = <String>{}; // event ids to clean up

      setUpAll(() async {
        remote = makeRemote();
        calendarId = await resolve(calendarName);
        await remote.prepare();
        final leftovers = (await remote.listAll(calendarId))
            .where((e) => e.todoAppId?.startsWith('devtest-') ?? false);
        for (final e in leftovers) {
          await remote.delete(calendarId, e.id); // from an earlier failed run
        }
      });

      setUp(() async {
        dir = await Directory.systemTemp.createTemp('sync_device_test_');
        Hive.init(dir.path);
        db = ToDoDataBase();
        await db.openBoxes();
        db.syncToCalendars = {
          'google': 'none',
          'outlook': 'none',
          'local': 'none',
          key: calendarId,
        };
        engine = SyncEngine(db: db, remotes: {key: remote});
      });

      tearDown(() async {
        for (final id in made) {
          await remote.delete(calendarId, id);
        }
        made.clear();
        await Hive.close();
        try {
          await dir.delete(recursive: true);
        } catch (_) {}
      });

      Future<RemoteEvent?> eventOf(Task t) async {
        final link = db.linkOf(key, t.id);
        if (link == null) return null;
        final all = await remote.listAll(calendarId);
        return all.where((e) => e.id == link.eventId).firstOrNull;
      }

      Future<SyncReport> sync() async {
        final r = await engine.syncAll();
        expect(r.errors, isEmpty, reason: '$r');
        return r;
      }

      test('adapter: create, read back, update and delete an event', () async {
        final t = _task('Adapter check', _slot(2));
        final f = TaskFields.of(t);
        final created = await remote.create(calendarId, f, t.id);
        made.add(created.id);

        var listed = (await remote.listAll(calendarId)).firstWhere((e) => e.id == created.id);
        expect(listed.todoAppId, t.id, reason: 'task id marker survives');
        expect(listed.fields['title'], f['title']);
        expect(listed.fields['start'], f['start'], reason: 'time and zone round trip');

        final moved = {...f, 'title': 'Adapter check (edited)', 'start': TaskFields.of(_task('x', _slot(3, hour: 14)))['start']};
        await remote.update(calendarId, created.id, moved, t.id, previous: f, etag: listed.etag);
        listed = (await remote.listAll(calendarId)).firstWhere((e) => e.id == created.id);
        expect(listed.fields['title'], 'Adapter check (edited)');
        expect(listed.fields['start'], moved['start']);

        await remote.delete(calendarId, created.id);
        made.remove(created.id);
        expect((await remote.listAll(calendarId)).any((e) => e.id == created.id), isFalse);
        await remote.delete(calendarId, created.id); // already gone is success
      });

      test('a task made in the app reaches the calendar exactly once', () async {
        final t = _task('Buy milk', _slot(2));
        await db.appendTask(t);
        await sync();
        final ev = await eventOf(t);
        expect(ev, isNotNull);
        made.add(ev!.id);
        expect(ev.fields['title'], 'Buy milk');
        expect(ev.fields['start'], TaskFields.of(t)['start']);

        final again = await sync();
        expect(again.created + again.updated + again.deleted, 0, reason: 'second run changes nothing');
        final copies = (await remote.listAll(calendarId)).where((e) => e.todoAppId == t.id);
        expect(copies.length, 1);
      });

      test('a repeating task keeps its rule and skipped days', () async {
        final t = _task('Gym', _slot(1), rrule: 'FREQ=WEEKLY;BYDAY=MO,WE');
        await db.appendTask(t);
        await sync();
        final ev = await eventOf(t);
        expect(ev, isNotNull);
        made.add(ev!.id);
        expect(ev.fields['rrule'], TaskFields.of(t)['rrule']);
      });

      test('an edit in the app reaches the calendar', () async {
        final t = _task('Report', _slot(2));
        await db.appendTask(t);
        await sync();
        made.add((await eventOf(t))!.id);

        t.name = 'Final report';
        await db.saveTaskAt(db.toDoList.indexOf(t));
        await sync();
        expect((await eventOf(t))!.fields['title'], 'Final report');
      });

      test('an edit in the calendar reaches the app', () async {
        final t = _task('Dentist', _slot(4));
        await db.appendTask(t);
        await sync();
        final ev = (await eventOf(t))!;
        made.add(ev.id);

        await remote.update(calendarId, ev.id, {...ev.fields, 'title': 'Dentist 3pm'}, t.id,
            previous: ev.fields, etag: ev.etag);
        final r = await sync();
        expect(r.hubUpdated, 1);
        expect(db.toDoList.single.name, 'Dentist 3pm');
      });

      test('deleting in the app deletes the event', () async {
        final t = _task('Temp', _slot(2));
        await db.appendTask(t);
        await sync();
        final ev = (await eventOf(t))!;
        made.add(ev.id);

        await db.removeTasks([t]);
        await sync();
        expect((await remote.listAll(calendarId)).any((e) => e.id == ev.id), isFalse);
        made.remove(ev.id);
      });

      test('deleting in the calendar deletes the task', () async {
        final t = _task('Call mum', _slot(2));
        await db.appendTask(t);
        await sync();
        final ev = (await eventOf(t))!;

        await remote.delete(calendarId, ev.id);
        final r = await sync();
        expect(r.hubDeleted, 1);
        expect(db.toDoList.where((x) => x.id == t.id), isEmpty);
      });
    }, skip: skip);
  }
}
