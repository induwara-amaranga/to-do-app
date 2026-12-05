import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_data.dart';

void main() {
  late TestDb tdb;
  setUpAll(() => initTestTimeZone('Asia/Colombo'));
  setUp(() async => tdb = await TestDb.open());
  tearDown(() => tdb.dispose());

  test('repeat copies fold into one series; links come from remoteEventIds', () async {
    final db = tdb.db;
    db.syncToCalendars = {'google': 'g-cal', 'outlook': 'none', 'local': 'l-cal'};
    db.saveSyncToCalendars();

    // The original, completed, plus copies made by the old repeat code.
    final original = makeTask('Gym', dueDate: '2026-12-01', dueTime: '00:30',
        repeatType: 'daily', completed: true, id: 'orig')
      ..remoteEventIds = ['local-ev', 'google-ev', ''];
    final copyDone = makeTask('Gym', dueDate: '2026-12-02', dueTime: '00:30',
        repeatType: 'daily', completed: true, source: 'repeat', id: 'c1')
      ..notificationIds = [11];
    final copyOpen = makeTask('Gym', dueDate: '2026-12-03', dueTime: '00:30',
        repeatType: 'daily', source: 'repeat', id: 'c2')
      ..notificationIds = [22];
    final other = makeTask('Pay rent', dueDate: '2026-12-05', id: 'rent');
    for (final t in [original, copyDone, copyOpen, other]) {
      await db.appendTask(t);
    }

    await db.migrateToSeriesAndLinks();

    expect(db.toDoList.map((t) => t.id), ['orig', 'rent']);
    final series = db.toDoList.first;
    expect(series.rrule, 'FREQ=DAILY');
    expect(series.seriesStart, '2026-12-01T00:30');
    expect(series.doneDates, ['20261201', '20261202']);
    expect(series.dueDate, '2026-12-03'); // the copy that was still open
    expect(series.completed, isFalse);
    expect(series.notificationIds, [22]); // its reminder moved over
    expect(db.notificationsToCancel, contains(11));

    expect(db.linkOf('google', 'orig')!.eventId, 'google-ev');
    expect(db.linkOf('local', 'orig')!.eventId, 'local-ev');
    expect(db.linkOf('outlook', 'orig'), isNull); // that calendar is off
    expect(db.linkOf('google', 'orig')!.base, isNull); // first sync: app wins

    // Survives a reload from disk.
    db.loadData();
    expect(db.toDoList.length, 2);
    expect(db.links.length, 2);
  });
}
