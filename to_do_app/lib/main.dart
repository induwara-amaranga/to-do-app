import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/pages/calendar_page.dart';
import 'package:to_do_app/pages/filtered_tasks_page.dart';
import 'package:to_do_app/pages/calender_sync_page.dart';
import 'package:to_do_app/pages/manage_categories_page.dart';
import 'package:to_do_app/pages/saved_timetables_page.dart';
import 'package:to_do_app/pages/statistics_page.dart';
import 'package:to_do_app/pages/settings_page.dart';
import 'package:to_do_app/pages/task_page.dart';
import 'package:to_do_app/providers/calendar_sync_provider.dart';
import 'package:to_do_app/providers/settings_providers.dart';
import 'package:to_do_app/providers/file_search_provider.dart';
import 'package:to_do_app/providers/data_provider.dart';
import 'package:to_do_app/services/google_sign.dart';
import 'package:to_do_app/services/outlook_sign.dart';
import 'package:to_do_app/themes/theme_provider.dart';
import 'package:to_do_app/providers/auth_provider.dart';
import 'package:to_do_app/providers/searching_provider.dart';
import 'services/notification_service.dart';
import 'package:to_do_app/services/firebase_setup.dart';
import 'package:to_do_app/services/ai_add_service.dart';
import 'package:to_do_app/services/app_startup.dart';
import 'package:to_do_app/sync/sync_engine.dart';
import 'package:to_do_app/services/background_sync.dart';
import 'package:to_do_app/services/reminder_rescheduler.dart';
import 'package:to_do_app/services/sync_setup.dart';
import 'package:to_do_app/services/crash_reporting.dart';
import 'package:to_do_app/services/drive_backup.dart';
import 'package:to_do_app/components/lock_gate.dart';
import 'package:to_do_app/l10n/app_localizations.dart';
import 'package:to_do_app/providers/language_provider.dart';
import 'package:to_do_app/services/time_zone_service.dart';
import 'package:to_do_app/services/widget_service.dart';
import 'package:intl/date_symbol_data_local.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final ToDoDataBase db = ToDoDataBase();
String? path;

/// Slow, network-bound start-up work. Runs after the first frame is on its
/// way; screens that need it await [AppStartup.ready].
Future<void> _initServices(AuthProvider auth, DataProvider data) async {
  await Future.wait([
    // Firebase (AI features). No-op until `flutterfire configure` is run.
    AppStartup.guard(FirebaseSetup.init),
    AppStartup.guard(() async {
      await GoogleAuthService.initApp();
      final user = GoogleAuthService.currentUser;
      if (user != null) {
        auth.setGoogleSignedIn(
          true,
          displayName: user.displayName ?? '',
          email: user.email,
          photoUrl: user.photoUrl ?? '',
        );
      }
    }),
    AppStartup.guard(() async {
      await OutlookAuthService.initialize();
      if (OutlookAuthService.accessToken != null) {
        auth.setOutlookSignedIn(true);
      }
    }),
    AppStartup.guard(() async {
      await NotificationService.init();
      // Once after the exact-alarm fix: reminders created while it failed
      // silently were never set.
      if (!db.remindersRebuilt) {
        await TimeZoneService.rescheduleAllReminders(db);
        db.remindersRebuilt = true;
      }
    }),
    AppStartup.guard(() async {
      // Times already on screen were computed with the saved zone; refresh
      // them only if detection found the device has moved.
      if (await AppStartup.detectTimeZone(db)) {
        data.markTasksChanged();
        await TimeZoneService.apply(db);
      }
    }),
  ]);

  // Reminders of repeat copies folded into their series by the v4 migration.
  if (db.notificationsToCancel.isNotEmpty) {
    await AppStartup.guard(() async {
      for (final id in db.notificationsToCancel) {
        await NotificationService.cancelNotification(id);
      }
      db.clearNotificationsToCancel();
    });
  }

  // Scheduling needs both the notification plugin and the final time zone.
  await AppStartup.guard(
    () => NotificationService.scheduleDailySummaryNotifications(db),
  );
  // Ticks made in the home-screen widget while the app was closed.
  await AppStartup.guard(() async {
    await WidgetService.registerCallback();
    await _applyWidgetActions(data, rescheduleNow: false);
  });
  // Reminders of tasks a sync moved (also from a background sync) or a
  // widget tick moved.
  await AppStartup.guard(() => ReminderRescheduler.run(db));
  await AppStartup.guard(() => WidgetService.refreshNow(db));
  await AppStartup.guard(() => BackgroundSync.configure(db));
}

/// Applies ticks queued by the home-screen widget, then takes them to the
/// calendars and reschedules reminders that moved.
Future<void> _applyWidgetActions(
  DataProvider data, {
  bool rescheduleNow = true,
}) async {
  final changed = await WidgetService.applyPendingActions(db);
  if (changed.isEmpty) return;
  data.markTasksChanged();
  SyncEngine.requestSoon();
  if (rescheduleNow && db.remindersToReschedule.isNotEmpty) {
    await AppStartup.ready;
    await ReminderRescheduler.run(db);
  }
}

// Kept alive for the app's lifetime.
// ignore: unused_element
AppLifecycleListener? _lifecycle;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // First, so start-up errors are caught; they are sent to Crashlytics once
  // Firebase is running (never from debug builds).
  CrashReporting.installHandlers();
  tz.initializeTimeZones();
  // Month and day names for every app language (display only; see
  // AppStrings.use).
  await initializeDateFormatting();

  // Only what the first screen needs: local data.
  await Hive.initFlutter();
  // A background sync may have the boxes open in this process: stop it first.
  await BackgroundSync.waitForBackgroundRun();
  await db.openBoxes();
  BackgroundSync.registerApp();
  path = db.boxPath;

  if (db.isFreshInstall) {
    db.createInitialData();
    await db.updateDataBase();
  } else {
    db.loadData();
  }
  // The zone first: the v4 migration evaluates repeat rules on local time.
  AppStartup.applySavedTimeZone(db);
  await db.runMigrations();
  // Recently deleted keeps tasks for 30 days.
  await AppStartup.guard(() => db.purgeBin());
  // A background backup run that finds the app alive asks it to back up.
  BackgroundSync.onBackupRequested = () => DriveBackup.autoBackupIfDue(db);

  // Signed out until the background restore below finishes; it updates this.
  final authProvider = AuthProvider();
  final dataProvider = DataProvider(db);
  final calendarSyncProvider = CalendarSyncProvider();

  // Home-screen widgets: every task or settings change redraws them; a tick
  // made in a widget is applied as soon as the widget pokes the app.
  db.onChanged = () => WidgetService.refreshSoon(db);
  BackgroundSync.onWidgetAction = () => _applyWidgetActions(dataProvider);
  // AI add from the widget while the app is running (in front or not): the
  // app adds the task itself, since it has the database open.
  BackgroundSync.onAiAddRequested = (text) async {
    await AppStartup.guard(() async {
      await AiAddService.add(db, text);
      dataProvider.markTasksChanged();
      SyncEngine.requestSoon();
    });
  };
  _lifecycle = AppLifecycleListener(
    onResume: () async {
      await _applyWidgetActions(dataProvider);
      // The phone may have changed zone while the app was in the background
      // (travel, or a change in Android settings).
      await AppStartup.guard(() async {
        if (await AppStartup.detectTimeZone(db)) {
          dataProvider.markTasksChanged();
          await TimeZoneService.apply(db);
        }
      });
      // Also covers a new day since the app was last in front.
      WidgetService.refreshSoon(db);
    },
  );

  // Git-style calendar sync: the app is the hub, each calendar's ToDoList
  // calendar a remote. Screens call requestSync() after edits.
  final engine = SyncSetup.createEngine(db)
    ..onHubChanged = dataProvider.markTasksChanged
    ..onStart = calendarSyncProvider.startSync
    ..onFinish = (_) {
      calendarSyncProvider.finishSync();
      // A calendar moved some tasks: their reminders follow (once the
      // notification plugin is ready).
      if (db.remindersToReschedule.isNotEmpty) {
        AppStartup.ready.then((_) => ReminderRescheduler.run(db));
      }
    };
  SyncEngine.install(engine);

  AppStartup.ready = _initServices(authProvider, dataProvider);

  runApp(
    MultiProvider(
      providers: [
        ...settingsBackedProviders(
          db,
          // Already-scheduled daily notifications and the home-screen
          // widgets carry text: redo them in the new language.
          onLanguageChanged: () {
            AppStartup.guard(
              () => NotificationService.scheduleDailySummaryNotifications(db),
            );
            AppStartup.guard(() => WidgetService.refreshNow(db));
          },
        ),
        ChangeNotifierProvider(create: (_) => SearchingProvider()),
        ChangeNotifierProvider.value(value: calendarSyncProvider),
        ChangeNotifierProvider(create: (_) => FileSearchProvider()),
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: dataProvider),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: context.watch<LanguageProvider>().locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: Provider.of<ThemeProvider>(context).themeData,
      // App lock (Settings › Data & privacy) covers every route.
      builder: (context, child) =>
          LockGate(enabled: () => db.appLock, child: child ?? const SizedBox()),
      initialRoute: '/',
      routes: {
        '/':
            (context) =>
                TaskPage(updateMissedTasks: true, db: db, filePath: path),
        '/savedTimetables': (context) => const SavedTimetablesPage(),
        '/manageCategories': (context) => const ManageCategoriesPage(),
        '/calendarSync': (context) => CalenderSyncPage(db: db),
        '/statistics': (context) => StatisticsPage(db: db),
        '/calendar': (context) => CalendarPage(db: db),
        '/settings': (context) => SettingsPage(db: db),
        '/filteredTasks':
            (context) => Filteredtaskspage(
              deleteFunction: null,
              onChanged: null,
              onTaskChanged: null,
              filterData: {},
              toDoList: [],
              categoryTypes: [],
            ),
      },
    );
  }
}
