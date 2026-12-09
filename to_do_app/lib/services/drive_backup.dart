import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:to_do_app/data/backup.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/services/google_drive_service.dart';
import 'package:to_do_app/services/google_sign.dart';
import 'package:to_do_app/services/sync_problem.dart';

/// Backup and restore of the tasks through Google Drive.
class DriveBackup {
  static Future<void>? _running;

  /// How often the automatic backup runs.
  static const autoInterval = Duration(hours: 20);

  static Future<void> _ready() async {
    if (!await GoogleAuthService.ensureApisReady()) {
      throw GoogleAuthService.lastError ?? const NotSignedInException();
    }
  }

  /// Uploads a backup now, replacing the previous one. Two taps (or a tap
  /// during the automatic backup) share one upload.
  static Future<void> backupNow(ToDoDataBase db) {
    return _running ??= () async {
      try {
        await _ready();
        final json = BackupCodec.encode(db);
        await GoogleDriveService.uploadBackup(json);
        // A dated copy per day (the last 7 are kept), so a mistake that
        // reached the latest backup can still be undone from an older one.
        await GoogleDriveService.uploadDailyCopy(json, DateTime.now());
        db.lastBackupAt = DateTime.now().toUtc();
      } finally {
        _running = null;
      }
    }();
  }

  /// Runs the daily automatic backup if it is switched on and due. Never
  /// throws: a failed automatic backup is retried at the next launch.
  static Future<void> autoBackupIfDue(ToDoDataBase db) async {
    if (!db.autoBackup) return;
    final last = db.lastBackupAt;
    if (last != null && DateTime.now().toUtc().difference(last) < autoInterval) return;
    try {
      await backupNow(db);
    } catch (e) {
      debugPrint('Automatic Drive backup failed: $e');
    }
  }

  /// The backup on Drive, or null if there is none. Falls back to the old
  /// "mybox" format that very old versions uploaded.
  static Future<BackupData?> fetch() async {
    await _ready();
    final json = await GoogleDriveService.downloadBackup();
    if (json != null) return BackupCodec.decode(json);
    return _fetchLegacy();
  }

  /// The dated copies on Drive, newest first (empty if none).
  static Future<List<BackupCopy>> listCopies() async {
    await _ready();
    return GoogleDriveService.listCopies();
  }

  /// One dated copy.
  static Future<BackupData> fetchCopy(BackupCopy copy) async {
    await _ready();
    return BackupCodec.decode(await GoogleDriveService.downloadCopy(copy.id));
  }

  static Future<BackupData?> _fetchLegacy() async {
    const boxName = 'legacy_restore';
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/$boxName.hive';
    if (!await GoogleDriveService.downloadLegacyBackup(path)) return null;
    final box = await Hive.openBox(boxName, path: dir.path);
    try {
      final data = BackupCodec.fromLegacyBox(box.get);
      return data.tasks.isEmpty ? null : data;
    } finally {
      await box.deleteFromDisk();
      final f = File(path);
      if (await f.exists()) await f.delete();
    }
  }
}
