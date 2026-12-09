import 'package:flutter/material.dart';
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
import 'package:to_do_app/services/app_startup.dart';
import 'package:to_do_app/sync/sync_engine.dart';
import 'package:to_do_app/services/background_sync.dart';
import 'package:to_do_app/services/reminder_rescheduler.dart';
import 'package:to_do_app/services/sync_setup.dart';
import 'package:to_do_app/services/crash_reporting.dart';
import 'package:to_do_app/services/drive_backup.dart';
import 'package:to_do_app/components/lock_gate.dart';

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
    AppStartup.guard(NotificationService.init),
    AppStartup.guard(() async {
      // Times already on screen were computed with the saved zone; refresh
      // them only if detection found the device has moved.
      if (await AppStartup.detectTimeZone(db)) data.markTasksChanged();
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
  // Reminders of tasks a sync moved (also from a background sync).
  await AppStartup.guard(() => ReminderRescheduler.run(db));
  await AppStartup.guard(() => BackgroundSync.configure(db));
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // First, so start-up errors are caught; they are sent to Crashlytics once
  // Firebase is running (never from debug builds).
  CrashReporting.installHandlers();
  tz.initializeTimeZones();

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
        ...settingsBackedProviders(db),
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
