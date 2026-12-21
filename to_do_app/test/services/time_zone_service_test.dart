import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/models/settings.dart';
import 'package:to_do_app/services/app_startup.dart';
import 'package:to_do_app/services/time_zone_service.dart';

import '../helpers/test_data.dart';

class _MemoryDb extends ToDoDataBase {
  int saves = 0;
  @override
  void saveSettings() => saves++;
}

void main() {
  setUp(() => initTestTimeZone('Asia/Colombo'));

  final january = DateTime.utc(2026, 1, 15, 12);
  final july = DateTime.utc(2026, 7, 15, 12);

  group('zones', () {
    test('lists real Region/City zones and UTC, not aliases', () {
      final z = TimeZoneService.zones();
      expect(z, containsAll(['UTC', 'Asia/Colombo', 'Asia/Kolkata', 'Asia/Kathmandu',
          'Asia/Tehran', 'Australia/Adelaide', 'America/St_Johns', 'Europe/London']));
      expect(z.where((n) => n.startsWith('US/') || n.startsWith('Etc/')), isEmpty);
      expect(z.length, greaterThan(300));
    });

    test('are sorted by the offset in force now', () {
      final z = TimeZoneService.zones(nowUtc: january);
      expect(z.indexOf('America/New_York'), lessThan(z.indexOf('UTC')));
      expect(z.indexOf('UTC'), lessThan(z.indexOf('Asia/Colombo')));
      expect(z.indexOf('Asia/Colombo'), lessThan(z.indexOf('Asia/Kathmandu')));
      expect(z.indexOf('Asia/Kathmandu'), lessThan(z.indexOf('Asia/Tokyo')));
    });
  });

  group('labels', () {
    test('offsets include daylight saving and half hours', () {
      final ny = tz.getLocation('America/New_York');
      expect(TimeZoneService.offsetLabel(ny, nowUtc: january), 'UTC-5');
      expect(TimeZoneService.offsetLabel(ny, nowUtc: july), 'UTC-4');
      expect(
        TimeZoneService.offsetLabel(tz.getLocation('Asia/Kathmandu'), nowUtc: july),
        'UTC+5:45',
      );
      expect(TimeZoneService.offsetLabel(tz.getLocation('UTC')), 'UTC');
    });

    test('picker and short labels', () {
      expect(
        TimeZoneService.pickerLabel('Asia/Colombo'),
        'Colombo (UTC+5:30) · Asia/Colombo',
      );
      expect(
        TimeZoneService.shortLabel('America/Argentina/Buenos_Aires', nowUtc: july),
        'Buenos Aires (UTC-3)',
      );
      // Saved by older versions of the picker: shown as it is.
      expect(
        TimeZoneService.shortLabel('UTC+5:30 (Colombo / Mumbai)'),
        'UTC+5:30 (Colombo / Mumbai)',
      );
    });
  });

  group('choose', () {
    test('a picked zone is applied, saved and kept as manual', () async {
      final db = _MemoryDb()..settings = const AppSettings(timeZoneLabel: 'Asia/Colombo');
      final changed = await TimeZoneService.choose(db, 'Asia/Tokyo');
      expect(changed, isTrue);
      expect(tz.local.name, 'Asia/Tokyo');
      expect(db.settings.timeZoneLabel, 'Asia/Tokyo');
      expect(db.settings.timeZoneManuallySet, isTrue);
      expect(db.saves, greaterThan(0));
      // A later launch keeps it instead of detecting.
      expect(await AppStartup.detectTimeZone(db, detect: () async => 'Europe/Paris'), isFalse);
      expect(tz.local.name, 'Asia/Tokyo');
    });

    test('Automatic goes back to following the phone', () async {
      final db = _MemoryDb()
        ..settings = const AppSettings(timeZoneLabel: 'Asia/Tokyo', timeZoneManuallySet: true);
      tz.setLocalLocation(tz.getLocation('Asia/Tokyo'));
      final changed = await TimeZoneService.choose(
        db,
        TimeZoneService.automatic,
        detect: () async => 'Europe/Paris',
      );
      expect(changed, isTrue);
      expect(tz.local.name, 'Europe/Paris');
      expect(db.settings.timeZoneManuallySet, isFalse);
      expect(db.settings.timeZoneLabel, 'Europe/Paris');
      // And keeps following it on later checks (e.g. after travelling).
      expect(await AppStartup.detectTimeZone(db, detect: () async => 'Asia/Dubai'), isTrue);
      expect(tz.local.name, 'Asia/Dubai');
    });

    test('choosing the zone already in use reports no change', () async {
      final db = _MemoryDb()..settings = const AppSettings(timeZoneLabel: 'Asia/Colombo');
      expect(await TimeZoneService.choose(db, 'Asia/Colombo'), isFalse);
    });

    test('an unknown zone is ignored', () async {
      final db = _MemoryDb();
      expect(await TimeZoneService.choose(db, 'Mars/Olympus'), isFalse);
      expect(tz.local.name, 'Asia/Colombo');
      expect(db.saves, 0);
    });
  });
}
