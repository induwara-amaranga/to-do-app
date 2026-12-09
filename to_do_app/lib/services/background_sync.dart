import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/services/app_startup.dart';
import 'package:to_do_app/services/drive_backup.dart';
import 'package:to_do_app/services/google_sign.dart';
import 'package:to_do_app/services/reminder_rescheduler.dart';
import 'package:to_do_app/services/sync_setup.dart';
import 'package:to_do_app/sync/sync_engine.dart';
import 'package:workmanager/workmanager.dart';

/// Entry point of the background isolate Android's WorkManager starts.
@pragma('vm:entry-point')
void backgroundSyncDispatcher() {
  Workmanager().executeTask((task, input) async {
    if (task == BackgroundSync.taskName) return BackgroundSync.runOnce();
    if (task == BackgroundSync.backupTaskName) return BackgroundSync.runBackup();
    return true;
  });
}

/// Hourly calendar sync while the app is closed (Android only), so changes
/// made in a calendar arrive, and reminders follow them, before the app is
/// opened. Also runs the daily automatic Google Drive backup
/// ([ToDoDataBase.autoBackup]) while the app is closed.
///
/// The app and a background run must never have the Hive boxes open at the
/// same time (two isolates writing one file corrupts it). Both run in the
/// same process, so they find each other through [IsolateNameServer]:
/// - the app registers [uiPortName] while it runs; a background run that
///   finds it just asks the app to sync instead of opening the boxes;
/// - a background run registers [bgPortName]; the app, starting up, asks it
///   to stop and waits for it to close the boxes before opening them.
class BackgroundSync {
  static const taskName = 'todo.calendarSync';
  static const _uniqueName = 'todo.calendarSync.hourly';
  static const uiPortName = 'todo_app_ui';
  static const bgPortName = 'todo_app_background_sync';
  static const _frequency = Duration(hours: 1);

  static const backupTaskName = 'todo.autoBackup';
  static const _backupUniqueName = 'todo.autoBackup.periodic';

  /// Checked this often; [DriveBackup.autoBackupIfDue] uploads once a day.
  static const _backupFrequency = Duration(hours: 6);

  /// Set by the app: runs the automatic backup with the app's own boxes
  /// when a background run finds the app alive.
  static Future<void> Function()? onBackupRequested;

  static bool get _supported => !kIsWeb && Platform.isAndroid;

  /// Registers or cancels the hourly job to match [ToDoDataBase.backgroundSync].
  /// Call at startup and when the setting changes.
  static Future<void> configure(ToDoDataBase db) async {
    if (!_supported) return;
    try {
      await Workmanager().initialize(backgroundSyncDispatcher);
      if (db.backgroundSync) {
        await Workmanager().registerPeriodicTask(
          _uniqueName,
          taskName,
          frequency: _frequency,
          initialDelay: const Duration(minutes: 15),
          existingWorkPolicy: ExistingWorkPolicy.keep,
          constraints: Constraints(networkType: NetworkType.connected),
          backoffPolicy: BackoffPolicy.exponential,
          backoffPolicyDelay: const Duration(minutes: 10),
        );
      } else {
        await Workmanager().cancelByUniqueName(_uniqueName);
      }
      await _configureBackup(db);
    } catch (e) {
      debugPrint('Background sync setup failed: $e');
    }
  }

  /// Registers or cancels the automatic-backup job to match
  /// [ToDoDataBase.autoBackup]. Call when that setting changes.
  static Future<void> configureBackup(ToDoDataBase db) async {
    if (!_supported) return;
    try {
      await Workmanager().initialize(backgroundSyncDispatcher);
      await _configureBackup(db);
    } catch (e) {
      debugPrint('Automatic backup setup failed: $e');
    }
  }

  static Future<void> _configureBackup(ToDoDataBase db) async {
    if (db.autoBackup) {
      await Workmanager().registerPeriodicTask(
        _backupUniqueName,
        backupTaskName,
        frequency: _backupFrequency,
        initialDelay: const Duration(minutes: 30),
        existingWorkPolicy: ExistingWorkPolicy.keep,
        constraints: Constraints(networkType: NetworkType.connected),
        backoffPolicy: BackoffPolicy.exponential,
        backoffPolicyDelay: const Duration(minutes: 30),
      );
    } else {
      await Workmanager().cancelByUniqueName(_backupUniqueName);
    }
  }

  // ─── App side ─────────────────────────────────────────────────────────

  static ReceivePort? _uiPort;

  /// Called by the app before it opens the Hive boxes: stops a background
  /// run that is in progress and waits (at most [timeout]) for it to close
  /// them.
  static Future<void> waitForBackgroundRun({
    Duration timeout = const Duration(seconds: 20),
  }) async {
    if (!_supported) return;
    // A name can outlive its isolate: only a live run answers.
    if (!await _isAlive(bgPortName, 'stop')) return;
    final until = DateTime.now().add(timeout);
    while (IsolateNameServer.lookupPortByName(bgPortName) != null &&
        DateTime.now().isBefore(until)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
  }

  /// Called by the app once its boxes are open: background runs from now on
  /// ask the app to sync instead.
  static void registerApp() {
    if (!_supported) return;
    IsolateNameServer.removePortNameMapping(uiPortName);
    final port = ReceivePort();
    _uiPort = port;
    IsolateNameServer.registerPortWithName(port.sendPort, uiPortName);
    port.listen((msg) {
      if (msg is List && msg.length == 2 && msg[1] is SendPort) {
        (msg[1] as SendPort).send('ok');
        if (msg[0] == 'sync') SyncEngine.requestSoon(delay: Duration.zero);
        if (msg[0] == 'backup') onBackupRequested?.call();
      }
    });
  }

  /// Sends [command] to the isolate registered as [name] and waits briefly
  /// for its answer. A registration whose isolate has died (Android can end
  /// the app's engine and keep the process) gets no answer and is removed.
  static Future<bool> _isAlive(String name, String command) async {
    final target = IsolateNameServer.lookupPortByName(name);
    if (target == null) return false;
    final reply = ReceivePort();
    try {
      target.send([command, reply.sendPort]);
      await reply.first.timeout(const Duration(seconds: 2));
      return true;
    } on TimeoutException {
      IsolateNameServer.removePortNameMapping(name);
      return false;
    } finally {
      reply.close();
    }
  }

  // ─── Background side ──────────────────────────────────────────────────

  /// One background sync. Returns true when the job is done (WorkManager
  /// retries on false).
  static Future<bool> runOnce() => _runWithBoxes('sync', (db, stopped) async {
    if (!db.backgroundSync) return;
    final engine = SyncSetup.createEngine(db, background: true)
      ..shouldStop = stopped;
    if (engine.enabledRemotes.isEmpty && engine.activeOneWay.isEmpty) return;

    final usesGoogle = engine.enabledRemotes.contains('google') ||
        engine.activeOneWay.any((c) => c.remote == 'google');
    if (usesGoogle) await GoogleAuthService.signInSilently();
    await engine.syncAll();
    if (!stopped()) await ReminderRescheduler.run(db);
  });

  /// One automatic-backup check: uploads to Drive if a day has passed since
  /// the last backup.
  static Future<bool> runBackup() => _runWithBoxes('backup', (db, stopped) async {
    if (!db.autoBackup) return;
    final last = db.lastBackupAt;
    if (last != null &&
        DateTime.now().toUtc().difference(last) < DriveBackup.autoInterval) {
      return; // not due: don't even sign in
    }
    await GoogleAuthService.signInSilently();
    if (stopped()) return;
    await DriveBackup.autoBackupIfDue(db);
  });

  /// Opens the boxes for [job] unless the app is alive in this process (then
  /// [command] asks the app to do the work instead), and always closes them.
  static Future<bool> _runWithBoxes(
    String command,
    Future<void> Function(ToDoDataBase db, bool Function() stopped) job,
  ) async {
    // The app is alive in this process: it does the work with its own boxes.
    if (await _isAlive(uiPortName, command)) return true;
    // The other job (sync or backup) has the boxes open: skip this run, the
    // next periodic one tries again.
    if (await _isAlive(bgPortName, 'ping')) return true;

    var stop = false;
    final port = ReceivePort();
    IsolateNameServer.removePortNameMapping(bgPortName);
    IsolateNameServer.registerPortWithName(port.sendPort, bgPortName);
    port.listen((msg) {
      if (msg is List && msg.length == 2 && msg[1] is SendPort) {
        if (msg[0] == 'stop') stop = true;
        (msg[1] as SendPort).send('ok');
      }
    });

    // WorkManager stops a job after 10 minutes. The run is never abandoned
    // half way (the boxes are closed below): it is asked to stop instead.
    final limit = Timer(const Duration(minutes: 8), () => stop = true);
    try {
      tzdata.initializeTimeZones();
      await Hive.initFlutter();
      // A new install or one the app hasn't migrated yet: leave it to the app.
      if (!await ToDoDataBase.diskSchemaIsCurrent()) return true;
      final db = ToDoDataBase();
      await db.openBoxes();
      if (db.isFreshInstall) return true;
      db.loadData();
      AppStartup.applySavedTimeZone(db);
      await job(db, () => stop);
      return true;
    } catch (e) {
      debugPrint('Background $command failed: $e');
      return true; // the next periodic run tries again
    } finally {
      limit.cancel();
      try {
        await Hive.close();
      } catch (_) {}
      IsolateNameServer.removePortNameMapping(bgPortName);
      port.close();
    }
  }

  @visibleForTesting
  static void disposeAppPort() {
    _uiPort?.close();
    _uiPort = null;
  }
}
