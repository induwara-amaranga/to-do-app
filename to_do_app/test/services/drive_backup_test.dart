import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:to_do_app/data/backup.dart';
import 'package:to_do_app/models/sub_task.dart';
import 'package:to_do_app/services/google_drive_service.dart';
import 'package:to_do_app/services/google_sign.dart';
import 'package:to_do_app/sync/sync_engine.dart';

import '../helpers/test_data.dart';
import '../sync/sync_engine_test.dart' show FakeRemote;

/// A tiny in-memory Google Drive: enough of files.list / create / update /
/// get?alt=media for the backup code.
class FakeDrive {
  final Map<String, Map<String, dynamic>> files = {}; // id -> metadata
  final Map<String, List<int>> content = {};
  int _seq = 0;
  int _clock = 0;

  http.Client get client => MockClient(_handle);

  Future<http.Response> _handle(http.Request req) async {
    final path = req.url.path;
    final json = {'content-type': 'application/json'};
    if (req.method == 'GET' && path.endsWith('/files')) {
      final q = req.url.queryParameters['q'] ?? '';
      final name = RegExp(r"name = '([^']+)'").firstMatch(q)?.group(1);
      final parent = RegExp(r"'([^']+)' in parents").firstMatch(q)?.group(1);
      final hits = files.values.where((f) =>
          (name == null || f['name'] == name) &&
          (parent == null || (f['parents'] as List? ?? []).contains(parent)));
      final sorted = hits.toList()
        ..sort((a, b) => (b['modifiedTime'] as String).compareTo(a['modifiedTime'] as String));
      return http.Response(jsonEncode({'files': sorted}), 200, headers: json);
    }
    if (req.method == 'GET' && req.url.queryParameters['alt'] == 'media') {
      final id = req.url.pathSegments.last;
      return http.Response.bytes(content[id] ?? [], 200,
          headers: {'content-type': 'application/json'});
    }
    if (req.method == 'POST' || req.method == 'PATCH') {
      final (meta, media) = _parse(req);
      final String id;
      if (req.method == 'POST') {
        id = 'f${_seq++}';
        files[id] = {'id': id, ...meta};
      } else {
        id = req.url.pathSegments.last;
        files[id]!.addAll(meta);
      }
      files[id]!['modifiedTime'] = '2026-01-01T00:00:${(_clock++).toString().padLeft(2, '0')}Z';
      if (media != null) content[id] = media;
      return http.Response(jsonEncode(files[id]), 200, headers: json);
    }
    if (req.method == 'DELETE') {
      final id = req.url.pathSegments.last;
      files.remove(id);
      content.remove(id);
      return http.Response('', 204);
    }
    return http.Response('not faked: ${req.method} ${req.url}', 500);
  }

  /// Metadata and media of a create/update request (plain JSON, or a
  /// multipart upload with the media possibly base64-encoded).
  (Map<String, dynamic>, List<int>?) _parse(http.Request req) {
    final type = req.headers['content-type'] ?? '';
    if (!type.contains('multipart')) {
      if (req.url.path.contains('/upload/')) return ({}, req.bodyBytes);
      return (req.body.isEmpty ? {} : jsonDecode(req.body) as Map<String, dynamic>, null);
    }
    final boundary = RegExp(r'boundary="?([^";]+)"?').firstMatch(type)!.group(1)!;
    final parts = req.body.split('--$boundary').where((p) => p.trim().isNotEmpty && p.trim() != '--');
    Map<String, dynamic> meta = {};
    List<int>? media;
    for (final p in parts) {
      final split = p.indexOf('\r\n\r\n');
      final headers = p.substring(0, split).toLowerCase();
      final body = p.substring(split + 4).replaceFirst(RegExp(r'\r\n$'), '');
      if (headers.contains('application/json') && meta.isEmpty && media == null &&
          body.trim().startsWith('{') && !headers.contains('base64')) {
        meta = jsonDecode(body) as Map<String, dynamic>;
      } else {
        media = headers.contains('base64')
            ? base64.decode(body.replaceAll(RegExp(r'\s'), ''))
            : utf8.encode(body);
      }
    }
    return (meta, media);
  }

  Iterable<Map<String, dynamic>> named(String name) =>
      files.values.where((f) => f['name'] == name);
}

void main() {
  late TestDb tdb;
  setUpAll(() => initTestTimeZone());
  setUp(() async => tdb = await TestDb.open());
  tearDown(() async {
    GoogleAuthService.driveApi = null;
    SyncEngine.uninstall();
    await tdb.dispose();
  });

  group('Drive storage', () {
    late FakeDrive fake;
    setUp(() {
      fake = FakeDrive();
      GoogleAuthService.driveApi = drive.DriveApi(fake.client);
    });

    test('no backup yet: download returns null', () async {
      expect(await GoogleDriveService.downloadBackup(), isNull);
    });

    test('backups replace one file in one folder instead of piling up copies', () async {
      await GoogleDriveService.uploadBackup('{"n":1}');
      await GoogleDriveService.uploadBackup('{"n":2}');
      await GoogleDriveService.uploadBackup('{"n":3}');
      expect(fake.named(GoogleDriveService.folderName), hasLength(1));
      expect(fake.named(GoogleDriveService.backupFileName), hasLength(1));
      expect(await GoogleDriveService.downloadBackup(), '{"n":3}');
    });

    test('one dated copy per day, the newest 7 kept', () async {
      final start = DateTime(2026, 12, 1);
      for (var i = 0; i < 10; i++) {
        await GoogleDriveService.uploadDailyCopy('{"day":$i}', start.add(Duration(days: i)));
      }
      // Same day again: replaced, not added.
      await GoogleDriveService.uploadDailyCopy('{"day":"9b"}', start.add(const Duration(days: 9)));
      final copies = await GoogleDriveService.listCopies();
      expect(copies, hasLength(GoogleDriveService.keepCopies));
      expect(copies.first.day, DateTime(2026, 12, 10));
      expect(copies.last.day, DateTime(2026, 12, 4));
      expect(await GoogleDriveService.downloadCopy(copies.first.id), '{"day":"9b"}');
      expect(fake.named(GoogleDriveService.folderName), hasLength(1));
    });

    test('copy names round-trip and other files are not copies', () {
      final name = GoogleDriveService.copyNameFor(DateTime(2026, 3, 7));
      expect(name, 'todo_backup_2026-03-07.json');
      expect(GoogleDriveService.dateOfCopy(name), DateTime(2026, 3, 7));
      expect(GoogleDriveService.dateOfCopy(GoogleDriveService.backupFileName), isNull);
    });

    test('a real backup survives the round trip through Drive', () async {
      await tdb.db.appendTask(makeTask('Pay rent', dueDate: utcDay(2), id: 'rent'));
      await GoogleDriveService.uploadBackup(BackupCodec.encode(tdb.db));
      final data = BackupCodec.decode((await GoogleDriveService.downloadBackup())!);
      expect(data.tasks.single.name, 'Pay rent');
    });
  });

  group('backup format', () {
    test('keeps every user field and drops device-only ones', () async {
      final t = makeTask('Gym', dueDate: utcDay(1), dueTime: '06:30', id: 'gym')
        ..note = 'legs'
        ..rrule = 'FREQ=WEEKLY;BYDAY=MO'
        ..seriesStart = '2026-12-01T06:30'
        ..exDates = ['20261208']
        ..doneDates = ['20261201']
        ..subtasks = [SubTask(name: 'stretch', completed: true)]
        ..notificationIds = [42]
        ..remoteEventIds = ['l', 'g', 'o'];
      await tdb.db.appendTask(t);
      tdb.db.categories = ['None', 'Health'];

      final back = BackupCodec.decode(BackupCodec.encode(tdb.db)).tasks.single;
      expect(back.id, 'gym');
      expect(back.note, 'legs');
      expect(back.rrule, 'FREQ=WEEKLY;BYDAY=MO');
      expect(back.seriesStart, '2026-12-01T06:30');
      expect(back.exDates, ['20261208']);
      expect(back.doneDates, ['20261201']);
      expect(back.subtasks.single.name, 'stretch');
      expect(back.subtasks.single.completed, isTrue);
      expect(back.remoteEventIds, ['', '', '']);
      final raw = jsonDecode(BackupCodec.encode(tdb.db)) as Map;
      expect(raw['categories'], ['None', 'Health']);
      expect(raw.toString(), isNot(contains('installId')));
    });

    test('rejects files that are not backups, damaged or from a newer app', () {
      expect(() => BackupCodec.decode('not json'), throwsFormatException);
      expect(() => BackupCodec.decode('{"format":"other"}'), throwsFormatException);
      expect(
        () => BackupCodec.decode('{"format":"todo-app-backup","version":99,"tasks":[]}'),
        throwsFormatException,
      );
    });

    test('reads the old "mybox" format', () {
      final data = BackupCodec.fromLegacyBox((k) => switch (k) {
        'TODOLIST' => [
          ['Old task', false, null, '2026-01-01', '10:00', 'Work', 'High', 'none', 0,
           'none', 'false', null, 'old-1'],
          ['No id', true],
        ],
        'CATEGORIES' => ['None', 'Work'],
        _ => null,
      });
      expect(data.tasks.map((t) => t.name), ['Old task', 'No id']);
      expect(data.tasks.first.id, 'old-1');
      expect(data.tasks.last.id, isNotEmpty);
      expect(data.categories, ['None', 'Work']);
    });
  });

  group('restore', () {
    test('replaces the tasks and reports reminders to cancel', () async {
      await tdb.db.appendTask(makeTask('Now', dueDate: utcDay(1), id: 'now')..notificationIds = [7]);
      final backup = BackupData(
        tasks: [makeTask('Then', dueDate: utcDay(2), id: 'then')..notificationIds = [9]],
        categories: const ['None', 'Old'],
        hidingCategories: const [],
      );
      final cancel = await BackupCodec.restore(tdb.db, backup);
      expect(tdb.db.toDoList.map((t) => t.id), ['then']);
      expect(tdb.db.toDoList.single.notificationIds, isEmpty);
      expect(cancel.toSet(), {7, 9});
      expect(tdb.db.categories, ['None', 'Old']);
      tdb.db.loadData(); // persisted
      expect(tdb.db.toDoList.map((t) => t.id), ['then']);
    });

    test('folds old per-occurrence repeat copies into one series', () async {
      final backup = BackupData(
        tasks: [
          makeTask('Gym', dueDate: '2026-12-01', dueTime: '06:00', repeatType: 'daily',
              completed: true, id: 'g0'),
          makeTask('Gym', dueDate: '2026-12-02', dueTime: '06:00', repeatType: 'daily',
              source: 'repeat', id: 'g1'),
        ],
        categories: const [],
        hidingCategories: const [],
      );
      await BackupCodec.restore(tdb.db, backup);
      expect(tdb.db.toDoList, hasLength(1));
      expect(tdb.db.toDoList.single.rrule, 'FREQ=DAILY');
    });

    test('calendars follow the restore without duplicates', () async {
      final google = FakeRemote('google');
      tdb.db.syncToCalendars = {'google': 'g', 'outlook': 'none', 'local': 'none'};
      final engine = SyncEngine(db: tdb.db, remotes: {'google': google});
      await tdb.db.appendTask(makeTask('Keep', dueDate: utcDay(2), id: 'keep'));
      await engine.syncAll();
      final backup = BackupCodec.decode(BackupCodec.encode(tdb.db));

      // After the backup: a new task and a rename.
      await tdb.db.appendTask(makeTask('Added later', dueDate: utcDay(3), id: 'later'));
      tdb.db.toDoList.first.name = 'Renamed';
      await tdb.db.saveTaskAt(0);
      await engine.syncAll();
      expect(google.events, hasLength(2));

      await BackupCodec.restore(tdb.db, backup);
      await engine.syncAll();
      expect(google.events.values.map((e) => e['title']), ['Keep']);

      // A new phone: same backup, no links, events already in the calendar.
      await tdb.db.removeLinksFor('google');
      await BackupCodec.restore(tdb.db, backup);
      await engine.syncAll();
      expect(google.events, hasLength(1));
      expect(tdb.db.toDoList, hasLength(1));
    });
  });
}
