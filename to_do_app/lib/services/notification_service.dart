import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/services/background_sync.dart';
import 'package:to_do_app/services/widget_service.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/utils/date_time_utils.dart';

//import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// What a reminder notification carries, so its buttons know which task
/// they are for. Stored as JSON; older reminders used a `[a, b, c]` list
/// text, which is still read.
class ReminderPayload {
  final String taskId;
  final String priority;
  final String due;
  final String title;
  final String body;

  /// Every reminder id scheduled for this task (Done and Tomorrow cancel
  /// the rest of them).
  final List<int> ids;

  const ReminderPayload({
    required this.taskId,
    required this.priority,
    required this.due,
    required this.title,
    required this.body,
    required this.ids,
  });

  /// From the positional list the schedulers build:
  /// [taskId, priority, due, title, body, ids].
  static ReminderPayload fromList(List<dynamic> l) {
    Object? at(int i) => i < l.length ? l[i] : null;
    final ids = at(5);
    return ReminderPayload(
      taskId: '${at(0) ?? ''}',
      priority: '${at(1) ?? 'Medium'}',
      due: '${at(2) ?? ''}',
      title: '${at(3) ?? AppStrings.current.screensNotifTaskReminder}',
      body: '${at(4) ?? ''}',
      ids: ids is List ? ids.whereType<int>().toList() : const [],
    );
  }

  String encode() => jsonEncode({
    'taskId': taskId,
    'priority': priority,
    'due': due,
    'title': title,
    'body': body,
    'ids': ids,
  });

  static ReminderPayload? decode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final text = raw.trim();
    if (text.startsWith('{')) {
      try {
        final m = jsonDecode(text) as Map<String, dynamic>;
        return ReminderPayload(
          taskId: '${m['taskId'] ?? ''}',
          priority: '${m['priority'] ?? 'Medium'}',
          due: '${m['due'] ?? ''}',
          title: '${m['title'] ?? AppStrings.current.screensNotifTaskReminder}',
          body: '${m['body'] ?? ''}',
          ids: (m['ids'] as List? ?? const []).whereType<int>().toList(),
        );
      } catch (_) {
        return null;
      }
    }
    // Old format: "[id, High, 2026-12-01 10:00:00.000, Task Reminder, name, [1, 2]]".
    // The name may itself hold commas, so the id list is found from the end.
    if (!text.startsWith('[') || !text.endsWith(']')) return null;
    final inner = text.substring(1, text.length - 1);
    final listStart = inner.lastIndexOf('[');
    final head =
        (listStart >= 0 ? inner.substring(0, listStart) : inner)
            .split(',')
            .map((e) => e.trim())
            .toList();
    if (head.isNotEmpty && head.last.isEmpty) head.removeLast();
    if (head.length < 4) return null;
    final ids =
        listStart >= 0
            ? inner
                .substring(listStart + 1)
                .replaceAll(']', '')
                .split(',')
                .map((e) => int.tryParse(e.trim()))
                .whereType<int>()
                .toList()
            : <int>[];
    return ReminderPayload(
      taskId: head[0],
      priority: head[1],
      due: head[2],
      title: head[3],
      body: head.skip(4).join(', '),
      ids: ids,
    );
  }

  /// The one notification id a task's snoozed reminder uses, so snoozing
  /// again replaces it instead of piling up.
  static int snoozeIdFor(String taskId) => 'snooze:$taskId'.hashCode;
}

@pragma('vm:entry-point')
class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const actionDone = 'mark_done';
  static const actionSnooze = 'snooze_10';
  static const actionTomorrow = 'snooze_tomorrow';

  /// Android shows at most three buttons on a notification. Labels are in
  /// the app language when the reminder is scheduled ([AppStrings]); a
  /// reminder scheduled from the background isolate (Snooze, Tomorrow) may
  /// get English ones, as that isolate does not know the chosen language.
  static List<AndroidNotificationAction> get _actions => [
    // Done works without opening the app ([handleResponse]).
    AndroidNotificationAction(
      actionDone,
      '✅ ${AppStrings.current.screensNotifActionDone}',
      showsUserInterface: false,
      cancelNotification: true,
    ),
    AndroidNotificationAction(
      actionSnooze,
      '⏰ ${AppStrings.current.screensNotifActionSnooze}',
      showsUserInterface: false,
      cancelNotification: true,
    ),
    AndroidNotificationAction(
      actionTomorrow,
      '📅 ${AppStrings.current.tomorrow}',
      showsUserInterface: false,
      cancelNotification: true,
    ),
  ];

  /// Marks a task done from a reminder's Done button. Set by the task list
  /// while it is open; until then the id waits in [pendingDoneTaskId].
  static void Function(String taskId)? onMarkDone;
  static String? pendingDoneTaskId;

  /// What the morning plan notification carries; tapping it opens the
  /// Daily plan screen ([onOpenDailyPlan], set by the task list, or
  /// [pendingOpenDailyPlan] until it is).
  static const dailyPlanPayload = '{"open":"daily_plan"}';
  static VoidCallback? onOpenDailyPlan;
  static bool pendingOpenDailyPlan = false;

  static Future<void> init() async {
    //init timezone handling
    //tz.initializeTimeZones();
    //var currentTimeZone = await FlutterTimezone.getLocalTimezone();
    //String zoneString = currentTimeZone.identifier;
    //tz.setLocalLocation(tz.getLocation(zoneString));
    //android intialization settings
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOSInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInit,
      iOS: iOSInit,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: onNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
    _initialized = true;

    // Done tapped while the app was closed: the tap launched the app.
    try {
      final launch = await _notifications.getNotificationAppLaunchDetails();
      final response = launch?.notificationResponse;
      if (launch?.didNotificationLaunchApp == true && response != null) {
        await handleResponse(response);
      }
    } catch (_) {}
  }

  static Future<bool> isNotificationPermissionGranted() async {
    if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
          _notifications
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();

      final bool? granted = await androidPlugin?.areNotificationsEnabled();
      return granted ?? false;
    }

    return (await Permission.notification.status).isGranted;
  }

  /// Asks for notification permission the first time a notification-backed
  /// feature is enabled, rather than at app start. Shows a rationale dialog
  /// before the system prompt, or points to app Settings if the permission
  /// was permanently denied. Returns true if notifications may be scheduled.
  ///
  /// [onDeclined] runs when the user says no: "Not Now", Deny in the system
  /// prompt, or the permission was already blocked.
  static Future<bool> ensureNotificationPermission(
    BuildContext context, {
    String? rationale,
    VoidCallback? onDeclined,
  }) async {
    if (await isNotificationPermissionGranted()) return true;
    if (!context.mounted) return false;
    final l = context.l10n;
    final rationaleText = rationale ?? l.screensNotifRationale;

    void showDeniedSnackBar() {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.screensNotifDenied),
          action: SnackBarAction(
            label: l.settings,
            onPressed: openAppSettings,
          ),
        ),
      );
    }

    if ((await Permission.notification.status).isPermanentlyDenied) {
      onDeclined?.call();
      showDeniedSnackBar();
      return false;
    }

    // Denied but requestable — show rationale dialog first
    if (!context.mounted) return false;
    final bool userAccepted =
        await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder:
              (dialogContext) => AlertDialog(
                title: Text(l.screensNotifEnableTitle),
                content: Text(rationaleText),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: Text(l.screensNotifNotNow),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: Text(l.screensNotifContinue),
                  ),
                ],
              ),
        ) ??
        false;

    if (!userAccepted) {
      onDeclined?.call();
      return false;
    }

    final bool granted = await requestNotificationPermission();
    if (!granted) {
      onDeclined?.call();
      showDeniedSnackBar();
    }
    return granted;
  }

  //show android dialog to request notification permission, returns true if granted, false if denied or permanently denied
  static Future<bool> requestNotificationPermission() async {
    bool granted = false;

    if (Platform.isAndroid) {
      // Request basic notification permission (Android 13+)
      final bool? result =
          await _notifications
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission();

      granted = result ?? false;

      // Request exact alarm permission (Android 12+)
      await _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestExactAlarmsPermission();
    } else if (Platform.isIOS) {
      final bool? result = await _notifications
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);

      granted = result ?? false;
    }

    return granted;
  }

  static NotificationDetails notificationDetails(
    String priority,
    bool isFullscreen, {
    bool showOnLockScreen = true,
    String? notifRingtoneUri,
    String? alarmRingtoneUri,
  }) {
    final visibility =
        showOnLockScreen
            ? NotificationVisibility.public
            : NotificationVisibility.secret;

    // Full-screen (alarm-like) reminders use the alarm ringtone; regular
    // reminders use the notification ringtone. Settings default to
    // placeholder names ("Chime"/"Radar") until the user actually picks a
    // tone via RingtonePicker, at which point they become content:// URIs.
    final String? soundUri = isFullscreen ? alarmRingtoneUri : notifRingtoneUri;
    final AndroidNotificationSound? sound =
        (soundUri != null && soundUri.startsWith('content://'))
            ? UriAndroidNotificationSound(soundUri)
            : null;
    // Android channels are immutable once created — a custom sound needs
    // its own channel id, or the first-ever sound wins forever.
    String channelId(String base) =>
        sound == null ? base : '${base}_${soundUri.hashCode}';
    switch (priority) {
      case "High":
        return NotificationDetails(
          android: AndroidNotificationDetails(
            channelId('high_task_channel_id'),
            AppStrings.current.screensNotifChannelHigh,
            channelDescription: AppStrings.current.screensNotifChannelHighDesc,
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
            sound: sound,
            enableVibration: true,
            fullScreenIntent: isFullscreen,
            visibility: visibility,
            color: const Color.fromARGB(255, 255, 161, 154),
            vibrationPattern: Int64List.fromList([0, 1000, 500, 2000]),
            actions: _actions,
          ),
          iOS: DarwinNotificationDetails(),
        );
      case "Medium":
        return NotificationDetails(
          android: AndroidNotificationDetails(
            channelId('medium_task_channel_id'),
            AppStrings.current.screensNotifChannelMedium,
            channelDescription:
                AppStrings.current.screensNotifChannelMediumDesc,
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
            sound: sound,
            visibility: visibility,
            color: const Color.fromARGB(255, 253, 244, 170),
            actions: _actions,
          ),
          iOS: DarwinNotificationDetails(),
        );
      case "Low":
        return NotificationDetails(
          android: AndroidNotificationDetails(
            'low_task_channel_id',
            AppStrings.current.screensNotifChannelLow,
            channelDescription: AppStrings.current.screensNotifChannelLowDesc,
            importance: Importance.max,
            priority: Priority.high,
            playSound: false,
            visibility: visibility,
            actions: _actions,
          ),
          iOS: DarwinNotificationDetails(),
        );
    }
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId('task_channel_id'),
        AppStrings.current.screensNotifChannelDefault,
        channelDescription: AppStrings.current.screensNotifChannelDefaultDesc,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: sound,
        visibility: visibility,
        actions: _actions,
      ),
      iOS: DarwinNotificationDetails(),
    );
  }

  /// Exact timing when Android allows it. Since Android 14, apps do not get
  /// the exact-alarm permission by default, and an exact schedule without it
  /// failed silently, so no reminder was set at all. Without it, reminders
  /// are inexact: Android may deliver them a few minutes late.
  static Future<AndroidScheduleMode> scheduleMode() async {
    try {
      final android = _notifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (await android?.canScheduleExactNotifications() == false) {
        return AndroidScheduleMode.inexactAllowWhileIdle;
      }
    } catch (_) {}
    return AndroidScheduleMode.exactAllowWhileIdle;
  }

  /// Whether reminders can be exact (see [scheduleMode]).
  static Future<bool> canScheduleExact() async =>
      await scheduleMode() == AndroidScheduleMode.exactAllowWhileIdle;

  /// Opens Android's "Alarms & reminders" setting for the app.
  static Future<void> requestExactAlarms() async {
    try {
      await _notifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestExactAlarmsPermission();
    } catch (_) {}
  }

  static bool _initialized = false;

  /// Initialises the plugin in an isolate that did not run [init] (a widget
  /// or background run) before it shows anything.
  static Future<void> ensureInitialized() async {
    if (_initialized) return;
    await _notifications.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: onNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
    _initialized = true;
  }

  /// A plain message (no buttons), e.g. "Added "Renew passport"" after AI
  /// add ran in the background. Tapping it opens the app. Never throws.
  static Future<void> showMessage({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      await ensureInitialized();
      await _notifications.show(
        id,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'app_messages',
            AppStrings.current.notifChannelMessages,
            channelDescription: AppStrings.current.notifChannelMessagesDesc,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            styleInformation: BigTextStyleInformation(body),
          ),
        ),
      );
    } catch (_) {}
  }

  static Future<void> showNotification({
    int id = 0,
    String? title,
    String? body,
    String? payload,
  }) async {
    return _notifications.show(
      id,
      title,
      body,
      notificationDetails("Low", false),
    );
  }

  static Future<void> sheduledTimeNotification({
    required List<dynamic> payload,
    required int id,
    required String title,
    required String body,
    required int year,
    required int month,
    required int day,
    required int hour,
    required int minutes,
    required String priority,
    required String repeatType,
    required bool isFullScreen,
    bool showOnLockScreen = true,
    String? notifRingtoneUri,
    String? alarmRingtoneUri,
  }) async {
    // Never prompt from here — callers obtain permission via
    // ensureNotificationPermission when the user enables a feature.
    if (!await isNotificationPermissionGranted()) return;
    final scheduledDateTime = tz.TZDateTime(
      tz.UTC, // 👈 local time (important)
      year,
      month,
      day,
      hour,
      minutes,
    );

    final now = tz.TZDateTime.now(tz.UTC);

    if (scheduledDateTime.isBefore(now)) {
      return;
    }

    /// 🔁 Decide repeat behavior
    DateTimeComponents? matchComponents;

    switch (repeatType.toLowerCase()) {
      case "daily":
        matchComponents = DateTimeComponents.time;
        break;

      case "weekly":
        matchComponents = DateTimeComponents.dayOfWeekAndTime;
        break;

      case "monthly":
        matchComponents = DateTimeComponents.dayOfMonthAndTime;
        break;

      case "none":
      default:
        matchComponents = null; // one-time notification
    }
    if (isFullScreen &&
        await _notifications
                .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin
                >()
                ?.requestFullScreenIntentPermission() ==
            false) {}

    try {
      final title0 =
          "$title ${priority == "High"
              ? "🔴"
              : priority == "Low"
              ? "🟢"
              : "🟡"}";

      await _notifications.zonedSchedule(
        id,
        title0,
        body,
        scheduledDateTime,
        notificationDetails(
          priority,
          isFullScreen,
          showOnLockScreen: showOnLockScreen,
          notifRingtoneUri: notifRingtoneUri,
          alarmRingtoneUri: alarmRingtoneUri,
        ),
        payload: ReminderPayload.fromList(payload).encode(),

        androidScheduleMode: await scheduleMode(),
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.wallClockTime,

        // 🔁 THIS enables repeating
        matchDateTimeComponents: matchComponents,
      );
    } catch (_) {}
  }

  static DateTime remainderDateTime(
    DateTime dueDate,
    DateTime dueTime,
    String remainderType,
    int remainderAmount,
  ) {
    // Combine due date and time
    DateTime fullDueDateTime = DateTime(
      dueDate.year,
      dueDate.month,
      dueDate.day,
      dueTime.hour,
      dueTime.minute,
    );

    // Subtract remainder
    switch (remainderType) {
      case "minutes":
        return fullDueDateTime.subtract(Duration(minutes: remainderAmount));
      case "hours":
        return fullDueDateTime.subtract(Duration(hours: remainderAmount));
      case "days":
        return fullDueDateTime.subtract(Duration(days: remainderAmount));
      case "weeks":
        return fullDueDateTime.subtract(Duration(days: 7 * remainderAmount));
      default:
        // if type is unknown, return the original date-time
        return fullDueDateTime;
    }
  }

  // @pragma('vm:entry-point')
  // static void notificationTapBackgroundAlt(
  //   NotificationResponse response,
  // ) async {
  //   // IMPORTANT: background isolate needs plugin initialization
  //   WidgetsFlutterBinding.ensureInitialized();
  //   final SharedPreferences prefs = await SharedPreferences.getInstance();

  //   // Write data to confirm background execution
  //   await prefs.setBool('notification_background_ran', true);
  //   await prefs.setString(
  //     'last_notification_action',
  //     response.actionId ?? 'no_action',
  //   );

  // }

  /// Buttons that do not open the app (Done, Snooze, Tomorrow). Runs in a
  /// background isolate. Snooze and Tomorrow only use the notification
  /// plugin; Done queues the tick like a widget tick and has it applied at
  /// once ([BackgroundSync.runWidgetQueue]: by the app if it is running,
  /// otherwise by a short background run that opens the database).
  @pragma('vm:entry-point')
  static Future<void> notificationTapBackground(
    NotificationResponse response,
  ) async {
    WidgetsFlutterBinding.ensureInitialized();
    await handleResponse(response, background: true);
  }

  @pragma('vm:entry-point')
  static void onNotificationResponse(NotificationResponse response) {
    handleResponse(response);
  }

  static Future<void> handleResponse(
    NotificationResponse response, {
    bool background = false,
  }) async {
    try {
      if (response.payload == dailyPlanPayload) {
        final open = onOpenDailyPlan;
        if (open != null) {
          open();
        } else {
          pendingOpenDailyPlan = true;
        }
        return;
      }
      final p = ReminderPayload.decode(response.payload);
      if (p == null || p.taskId.isEmpty) return;
      switch (response.actionId) {
        case actionSnooze:
          await snooze(p, const Duration(minutes: 10));
        case actionTomorrow:
          // The rest of today's reminders for it would only nag again.
          for (final id in p.ids) {
            await cancelNotification(id);
          }
          await snooze(p, const Duration(days: 1));
        case actionDone:
          for (final id in [...p.ids, ReminderPayload.snoozeIdFor(p.taskId)]) {
            await cancelNotification(id);
          }
          if (background) {
            await WidgetService.enqueueDone(p.taskId, p.due);
            await BackgroundSync.runWidgetQueue();
            return;
          }
          // Done of a reminder scheduled before Done worked in the
          // background: it opened the app.
          final handler = onMarkDone;
          if (handler != null) {
            handler(p.taskId);
          } else {
            pendingDoneTaskId = p.taskId;
          }
        case 'dismiss': // button of older reminders
          for (final id in p.ids) {
            await cancelNotification(id);
          }
      }
    } catch (_) {}
  }

  /// Shows [p]'s reminder again after [by], as a one-off reminder with the
  /// task's snooze id (snoozing again replaces it).
  static Future<void> snooze(ReminderPayload p, Duration by) async {
    final at = DateTime.now().toUtc().add(by);
    final id = ReminderPayload.snoozeIdFor(p.taskId);
    await sheduledTimeNotification(
      payload: [
        p.taskId,
        p.priority,
        p.due,
        p.title,
        p.body,
        [id],
      ],
      id: id,
      title: p.title,
      body: p.body,
      year: at.year,
      month: at.month,
      day: at.day,
      hour: at.hour,
      minutes: at.minute,
      priority: p.priority,
      repeatType: 'none',
      isFullScreen: false,
    );
  }

  // Reschedule a notification
  static Future<void> rescheduleNotification({
    required List<dynamic> payload,
    required int id,
    required String title,
    required String body,
    required DateTime newTime,
    required String repeatType,
    required bool isFullscreen,
  }) async {
    // 1️⃣ Cancel the old notification
    await cancelNotification(id);

    // 2️⃣ Schedule the new one
    await sheduledTimeNotification(
      isFullScreen: isFullscreen,
      repeatType: repeatType,
      payload: payload,
      id: id,
      title: title,
      body: body,
      year: newTime.year,
      month: newTime.month,
      day: newTime.day,
      hour: newTime.hour,
      minutes: newTime.minute,
      priority: payload[1],
    );
  }

  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  //function to cancel specific notification
  static Future<void> cancelNotification(int id) async {
    try {
      await _notifications.cancel(id);
    } catch (_) {}
    //if there is no notification with id, nothing happens
  }

  // ── Daily summary notifications (Settings › Notifications › Behavior) ───
  // Fixed IDs so re-running this is idempotent (reschedule cancels+replaces
  // the same notification rather than piling up new ones).
  static const int _morningPlanId = 900001;
  static const int _eveningReviewId = 900002;
  static const int _taskOverviewId = 900003;

  /// Schedules (or cancels, if the toggle is off) the three daily summary
  /// notifications. Safe to call repeatedly — call at app startup and again
  /// whenever the relevant settings change. Never prompts for permission;
  /// enabled summaries are skipped until permission has been granted.
  static Future<void> scheduleDailySummaryNotifications(ToDoDataBase db) async {
    await _scheduleOrCancelDaily(
      db: db,
      enabled: db.settings.morningPlan,
      id: _morningPlanId,
      hour: 7,
      minute: 30,
      title: "${AppStrings.current.screensNotifMorningTitle} ☀️",
      body: AppStrings.current.screensNotifMorningBody,
      payload: dailyPlanPayload,
    );
    await _scheduleOrCancelDaily(
      db: db,
      enabled: db.settings.eveningReview,
      id: _eveningReviewId,
      hour: 21,
      minute: 0,
      title: "${AppStrings.current.screensNotifEveningTitle} 🌙",
      body: AppStrings.current.screensNotifEveningBody,
    );
    await _scheduleOrCancelDaily(
      db: db,
      enabled: db.settings.taskOverview,
      id: _taskOverviewId,
      hour: 12,
      minute: 0,
      title: "${AppStrings.current.screensNotifOverviewTitle} 📋",
      body: AppStrings.current.screensNotifOverviewBody,
    );
  }

  static Future<void> _scheduleOrCancelDaily({
    required ToDoDataBase db,
    required bool enabled,
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!enabled) {
      await cancelNotification(id);
      return;
    }
    if (!await isNotificationPermissionGranted()) return;
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    try {
      await _notifications.zonedSchedule(
        id,
        title,
        body,
        scheduled,
        notificationDetails(
          "Medium",
          false,
          showOnLockScreen: db.settings.lockScreenReminder,
          notifRingtoneUri: db.settings.notifRingtone,
        ),
        androidScheduleMode: await scheduleMode(),
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.wallClockTime,
        matchDateTimeComponents: DateTimeComponents.time, // repeats daily
        payload: payload,
      );
    } catch (_) {}
  }

  static Future<void> scheduleInitialRemainderForTask(
    String id,
    BuildContext context,
    Map<String, dynamic> taskDetails,
    ToDoDataBase db,
    int index,
  ) async {
    if (DateTimeUtilsHelper.parseDate(taskDetails['dueDate']) == null ||
        DateTimeUtilsHelper.parseTime(taskDetails['dueTime']) == null) {
      return;
    }

    // --- Permission check ---
    // Asks when a task first needs a reminder. After a "Not Now" it stops
    // asking on every add or edit; Settings can still turn notifications on.
    if (!await isNotificationPermissionGranted()) {
      if (db.notificationPromptDeclined || !context.mounted) return;
      if (!await ensureNotificationPermission(
        context,
        rationale: context.l10n.screensNotifRationaleTask,
        onDeclined: () => db.notificationPromptDeclined = true,
      )) {
        return;
      }
    }
    await scheduleRemindersFor(id, taskDetails, db, index);
  }

  /// [task]'s reminders, scheduled afresh for its current due date. Never
  /// prompts (no screen needed): without notification permission nothing
  /// is scheduled. Used after a sync moved the task.
  static Future<void> scheduleTaskReminders(Task task, ToDoDataBase db) async {
    await cancelTaskReminders(task);
    final index = db.toDoList.indexOf(task);
    if (index < 0 ||
        task.completed ||
        task.reminderAmount < 0 ||
        task.reminderType == null ||
        task.reminderType == 'none' ||
        task.dueDate == null) {
      if (index >= 0) await db.saveTaskAt(index);
      return;
    }
    await scheduleRemindersFor(
      task.id,
      {
        'dueDate': task.dueDate,
        'dueTime': task.dueTime,
        'taskName': task.name,
        'taskPriority': task.priority,
        'remainderType': task.reminderType,
        'remainderAmount': task.reminderAmount,
        'repeatType': RepeatSeries.reminderRepeatType(task),
      },
      db,
      index,
    );
  }

  /// Cancels every reminder of [task], including a snoozed one.
  static Future<void> cancelTaskReminders(Task task) async {
    for (final id in [
      ...task.notificationIds,
      ReminderPayload.snoozeIdFor(task.id),
    ]) {
      await cancelNotification(id);
    }
    task.notificationIds = [];
  }

  /// Schedules the reminders described by [taskDetails] for the task at
  /// [index] and stores their ids on it. Does not ask for permission.
  static Future<void> scheduleRemindersFor(
    String id,
    Map<String, dynamic> taskDetails,
    ToDoDataBase db,
    int index,
  ) async {
    List<Task> toDoList = db.toDoList;
    DateTime? dueDate = DateTimeUtilsHelper.parseDate(taskDetails['dueDate']);
    DateTime? dueTime = DateTimeUtilsHelper.parseTime(taskDetails['dueTime']);
    if (dueDate == null || dueTime == null) return;
    if (index < 0 || index >= toDoList.length) return;
    final scheduledIds = <int>[];

    // --- Custom user-defined reminder ---
    if (taskDetails['remainderAmount'] >= 0 &&
        taskDetails['remainderType'] != "none") {
      DateTime reminderDateTime = NotificationService.remainderDateTime(
        dueDate,
        dueTime,
        taskDetails['remainderType'],
        taskDetails['remainderAmount'],
      );

      int reminderId = id.hashCode;

      try {
        await NotificationService.sheduledTimeNotification(
          isFullScreen: false,
          showOnLockScreen: db.settings.lockScreenReminder,
          notifRingtoneUri: db.settings.notifRingtone,
          alarmRingtoneUri: db.settings.alarmRingtone,
          repeatType: taskDetails["repeatType"],
          priority: taskDetails['taskPriority'],
          id: reminderId,
          title: AppStrings.current.screensNotifTaskReminder,
          body: taskDetails['taskName'],
          year: reminderDateTime.year,
          month: reminderDateTime.month,
          day: reminderDateTime.day,
          hour: reminderDateTime.hour,
          minutes: reminderDateTime.minute,
          payload: [
            id,
            taskDetails['taskPriority'],
            DateTimeUtilsHelper.combineDateAndTime(dueDate, dueTime),
            AppStrings.current.screensNotifTaskReminder,
            taskDetails['taskName'],
            [reminderId],
          ],
        );
      } catch (_) {}

      scheduledIds.add(reminderId);
    }

    // --- Priority-based interval reminders ---
    if (taskDetails['taskPriority'] == "High" ||
        taskDetails['taskPriority'] == "Medium") {
      final int hoursBeforeStart =
          taskDetails['taskPriority'] == "High" ? 2 : 1;
      final bool isHighPriority = taskDetails['taskPriority'] == "High";

      List<DateTime> reminderTimes = [];
      List<int> reminderIds = [];

      DateTime startReminder = DateTimeUtilsHelper.utcDateTimeFromUTCvalues(
        NotificationService.remainderDateTime(
          dueDate,
          dueTime,
          'hours',
          hoursBeforeStart,
        ),
      );
      DateTime endReminder = DateTimeUtilsHelper.utcDateTimeFromUTCvalues(
        NotificationService.remainderDateTime(dueDate, dueTime, 'hours', 0),
      );

      reminderTimes.add(startReminder);
      reminderIds.add((id + startReminder.toString()).hashCode);

      while (reminderTimes.last.isBefore(endReminder)) {
        DateTime nextReminder = reminderTimes.last.add(
          const Duration(minutes: 30),
        );
        if (!nextReminder.isAfter(endReminder)) {
          reminderTimes.add(nextReminder);
          reminderIds.add((id + nextReminder.toString()).hashCode);
        } else {
          break;
        }
      }

      bool isFullScreen = isHighPriority;

      int i = 0;

      for (DateTime reminderTime in reminderTimes) {
        if (reminderTime.isBefore(DateTime.now().toUtc())) {
          isFullScreen = false;
          continue;
        }
        try {
          await NotificationService.sheduledTimeNotification(
            isFullScreen: isFullScreen,
            showOnLockScreen: db.settings.lockScreenReminder,
            notifRingtoneUri: db.settings.notifRingtone,
            alarmRingtoneUri: db.settings.alarmRingtone,
            repeatType: taskDetails["repeatType"],
            priority: taskDetails['taskPriority'],
            id: reminderIds[i],
            title: AppStrings.current.screensNotifTaskReminder,
            body: taskDetails['taskName'],
            year: reminderTime.year,
            month: reminderTime.month,
            day: reminderTime.day,
            hour: reminderTime.hour,
            minutes: reminderTime.minute,
            payload: [
              id,
              taskDetails['taskPriority'],
              DateTimeUtilsHelper.combineDateAndTime(dueDate, dueTime),
              AppStrings.current.screensNotifTaskReminder,
              taskDetails['taskName'],
              reminderIds,
            ],
          );
        } catch (_) {}
        isFullScreen = false; // only first notification is fullscreen
        i++;
      }

      scheduledIds.addAll(reminderIds);
    }

    // Both kinds are kept, so cancelling the task cancels all of them.
    toDoList[index].notificationIds = scheduledIds;
    await db.saveTaskAt(index);
  }
}
