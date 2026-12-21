import 'package:timezone/timezone.dart' as tz;
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/services/app_startup.dart';
import 'package:to_do_app/services/notification_service.dart';
import 'package:to_do_app/services/reminder_rescheduler.dart';
import 'package:to_do_app/services/widget_service.dart';
import 'package:to_do_app/utils/date_time_utils.dart';

/// The time zone the app shows times in (`tz.local`), as chosen in
/// Settings › Date & Time: automatic (the phone's zone, detected by
/// `flutter_timezone`) or one the user picked.
///
/// Tasks are stored in UTC, so changing the zone never changes when a task is
/// due, only the clock time it is shown at. What does depend on the zone, and
/// must follow it, is anything scheduled by wall-clock time: repeating
/// reminders and the daily summary notifications ([apply]).
class TimeZoneService {
  /// Picker value for "follow the phone".
  static const automatic = 'automatic';

  static final RegExp _region = RegExp(
    r'^(Africa|America|Antarctica|Asia|Atlantic|Australia|Europe|Indian|Pacific)/',
  );

  static List<String>? _zones;

  /// Every named zone (Region/City), sorted by its current UTC offset, then
  /// name. Legacy aliases such as "US/Eastern" and fixed "Etc/GMT+5" zones
  /// are left out; UTC itself is included.
  static List<String> zones({DateTime? nowUtc}) {
    if (_zones != null && nowUtc == null) return _zones!;
    final now = (nowUtc ?? DateTime.now().toUtc()).millisecondsSinceEpoch;
    final names = [
      'UTC',
      ...tz.timeZoneDatabase.locations.keys.where(_region.hasMatch),
    ];
    int offset(String n) =>
        tz.getLocation(n).timeZone(now).offset; // milliseconds
    names.sort((a, b) {
      final c = offset(a).compareTo(offset(b));
      return c != 0 ? c : a.compareTo(b);
    });
    return nowUtc == null ? _zones = names : names;
  }

  /// "UTC+5:30", "UTC-4", "UTC" for [location] at [nowUtc] (daylight saving
  /// included, so it is always the offset in force now).
  static String offsetLabel(tz.Location location, {DateTime? nowUtc}) {
    final now = (nowUtc ?? DateTime.now().toUtc()).millisecondsSinceEpoch;
    final minutes = location.timeZone(now).offset ~/ 60000;
    if (minutes == 0) return 'UTC';
    final sign = minutes < 0 ? '-' : '+';
    final h = minutes.abs() ~/ 60, m = minutes.abs() % 60;
    return 'UTC$sign$h${m == 0 ? '' : ':${m.toString().padLeft(2, '0')}'}';
  }

  /// The city part of an IANA id: "America/Argentina/Buenos_Aires" →
  /// "Buenos Aires".
  static String city(String iana) =>
      iana.split('/').last.replaceAll('_', ' ');

  /// What the picker shows for a zone: "Colombo (UTC+5:30) · Asia/Colombo".
  static String pickerLabel(String iana, {DateTime? nowUtc}) {
    final loc = DateTimeUtilsHelper.locationFromTimeZoneLabel(iana);
    if (loc == null) return iana;
    return '${city(iana)} (${offsetLabel(loc, nowUtc: nowUtc)}) · $iana';
  }

  /// Short form for the Settings row: "Colombo (UTC+5:30)". Older saved
  /// friendly labels ("UTC+5:30 (Colombo / Mumbai)") are shown as they are.
  static String shortLabel(String stored, {DateTime? nowUtc}) {
    if (stored.startsWith('UTC+') || stored.startsWith('UTC-')) return stored;
    final loc = DateTimeUtilsHelper.locationFromTimeZoneLabel(stored);
    if (loc == null) return stored;
    return '${city(stored)} (${offsetLabel(loc, nowUtc: nowUtc)})';
  }

  /// Applies the choice made in Settings and returns true if `tz.local`
  /// changed. [detect] is injectable for tests.
  static Future<bool> choose(
    ToDoDataBase db,
    String choice, {
    Future<String> Function()? detect,
  }) async {
    final before = tz.local.name;
    if (choice == automatic) {
      db.settings = db.settings.copyWith(timeZoneManuallySet: false);
      db.saveSettings();
      await AppStartup.detectTimeZone(db, detect: detect);
    } else {
      final location = DateTimeUtilsHelper.locationFromTimeZoneLabel(choice);
      if (location == null) return false;
      tz.setLocalLocation(location);
      db.settings = db.settings.copyWith(
        timeZoneLabel: choice,
        timeZoneManuallySet: true,
      );
      db.saveSettings();
    }
    return tz.local.name != before;
  }

  /// After `tz.local` changed: schedules the reminders and daily summaries
  /// again (they repeat at a clock time in the old zone otherwise) and
  /// redraws the home-screen widgets. Never throws.
  static Future<void> apply(ToDoDataBase db) async {
    await rescheduleAllReminders(db);
    await AppStartup.guard(
      () => NotificationService.scheduleDailySummaryNotifications(db),
    );
    await AppStartup.guard(() => WidgetService.refreshNow(db));
  }

  /// Schedules every open task's reminders again. Never throws.
  static Future<void> rescheduleAllReminders(ToDoDataBase db) async {
    for (final t in db.toDoList) {
      if (!t.completed &&
          t.reminderAmount >= 0 &&
          t.reminderType != null &&
          t.reminderType != 'none' &&
          t.dueDate != null) {
        db.addReminderToReschedule(t.id);
      }
    }
    await AppStartup.guard(() => ReminderRescheduler.run(db));
  }
}
