import 'dart:convert';
import 'dart:io';

import 'package:googleapis/drive/v3.dart' as drive;
import 'package:to_do_app/services/google_sign.dart';
import 'package:to_do_app/services/sync_problem.dart';

/// Google Drive access for backups. Uses the drive.file scope: the app sees
/// only the folder and files it created itself.
///
/// Layout: one folder "ToDoListData" holding "todo_backup.json" (the latest
/// backup, updated in place) and one dated copy per day,
/// "todo_backup_2026-12-10.json", of which the newest [keepCopies] are kept.
class GoogleDriveService {
  static const folderName = 'ToDoListData';
  static const backupFileName = 'todo_backup.json';

  /// Written by very old versions (the whole positional "mybox" database).
  static const legacyFileName = 'mybox.hive';

  static const _folderMime = 'application/vnd.google-apps.folder';

  /// Dated copies kept on Drive (one per day).
  static const keepCopies = 7;
  static const copyPrefix = 'todo_backup_';

  /// "todo_backup_2026-12-10.json" for the local date of [day].
  static String copyNameFor(DateTime day) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '$copyPrefix${day.year}-${two(day.month)}-${two(day.day)}.json';
  }

  /// The date in a copy's name, or null for any other file.
  static DateTime? dateOfCopy(String name) {
    final m = RegExp(r'^todo_backup_(\d{4}-\d{2}-\d{2})\.json$').firstMatch(name);
    return m == null ? null : DateTime.tryParse(m[1]!);
  }

  // Getter so a sign-in done anywhere else in the app is picked up.
  static drive.DriveApi get _api {
    final api = GoogleAuthService.driveApi;
    if (api == null) throw const NotSignedInException();
    return api;
  }

  /// The backup folder's id, or null if it doesn't exist yet. When several
  /// exist (older versions could create more), the oldest is used, so every
  /// phone picks the same one.
  static Future<String?> findFolder() async {
    final res = await _api.files.list(
      q: "name = '$folderName' and mimeType = '$_folderMime' and trashed = false",
      orderBy: 'createdTime',
      spaces: 'drive',
      $fields: 'files(id)',
    );
    return res.files?.firstOrNull?.id;
  }

  static Future<String> getOrCreateFolder() async {
    final existing = await findFolder();
    if (existing != null) return existing;
    final created = await _api.files.create(
      drive.File()
        ..name = folderName
        ..mimeType = _folderMime,
      $fields: 'id',
    );
    return created.id!;
  }

  /// The newest file called [name] in [folderId].
  static Future<drive.File?> findFile(String folderId, String name) async {
    final res = await _api.files.list(
      q: "name = '$name' and '$folderId' in parents and trashed = false",
      orderBy: 'modifiedTime desc',
      spaces: 'drive',
      $fields: 'files(id, modifiedTime, size)',
    );
    return res.files?.firstOrNull;
  }

  /// Writes [json] as the backup file, replacing the previous backup.
  static Future<void> uploadBackup(String json) async {
    final folderId = await getOrCreateFolder();
    final bytes = utf8.encode(json);
    final media = drive.Media(
      Stream.value(bytes),
      bytes.length,
      contentType: 'application/json',
    );
    final existing = await findFile(folderId, backupFileName);
    if (existing != null) {
      await _api.files.update(drive.File(), existing.id!, uploadMedia: media);
    } else {
      await _api.files.create(
        drive.File()
          ..name = backupFileName
          ..mimeType = 'application/json'
          ..parents = [folderId],
        uploadMedia: media,
      );
    }
  }

  /// Writes [json] as the dated copy for [day] (today's copy is replaced if
  /// it exists), then deletes all but the newest [keepCopies] copies.
  static Future<void> uploadDailyCopy(String json, DateTime day) async {
    final folderId = await getOrCreateFolder();
    final name = copyNameFor(day);
    final bytes = utf8.encode(json);
    final media = drive.Media(
      Stream.value(bytes),
      bytes.length,
      contentType: 'application/json',
    );
    final existing = await findFile(folderId, name);
    if (existing != null) {
      await _api.files.update(drive.File(), existing.id!, uploadMedia: media);
    } else {
      await _api.files.create(
        drive.File()
          ..name = name
          ..mimeType = 'application/json'
          ..parents = [folderId],
        uploadMedia: media,
      );
    }
    final copies = await listCopies(folderId: folderId);
    for (final old in copies.skip(keepCopies)) {
      await _api.files.delete(old.id);
    }
  }

  /// The dated copies, newest first.
  static Future<List<BackupCopy>> listCopies({String? folderId}) async {
    folderId ??= await findFolder();
    if (folderId == null) return [];
    final res = await _api.files.list(
      q: "name contains '$copyPrefix' and '$folderId' in parents and trashed = false",
      spaces: 'drive',
      $fields: 'files(id, name, modifiedTime)',
    );
    final copies = <BackupCopy>[
      for (final f in res.files ?? const <drive.File>[])
        if (f.id != null && dateOfCopy(f.name ?? '') != null)
          BackupCopy(f.id!, dateOfCopy(f.name!)!, f.modifiedTime),
    ]..sort((a, b) => b.day.compareTo(a.day));
    return copies;
  }

  /// A dated copy's text.
  static Future<String> downloadCopy(String fileId) async =>
      utf8.decode(await _download(fileId));

  /// The backup file's text, or null if there is no backup.
  static Future<String?> downloadBackup() async {
    final folderId = await findFolder();
    if (folderId == null) return null;
    final file = await findFile(folderId, backupFileName);
    if (file == null) return null;
    final bytes = await _download(file.id!);
    return utf8.decode(bytes);
  }

  /// Saves an old-format backup to [savePath]. Returns false if none.
  static Future<bool> downloadLegacyBackup(String savePath) async {
    final folderId = await findFolder();
    if (folderId == null) return false;
    final file = await findFile(folderId, legacyFileName);
    if (file == null) return false;
    await File(savePath).writeAsBytes(await _download(file.id!), flush: true);
    return true;
  }

  static Future<List<int>> _download(String fileId) async {
    final media =
        await _api.files.get(fileId, downloadOptions: drive.DownloadOptions.fullMedia)
            as drive.Media;
    final out = <int>[];
    await for (final chunk in media.stream) {
      out.addAll(chunk);
    }
    return out;
  }
}

/// One dated backup copy on Drive.
class BackupCopy {
  final String id;

  /// The (local) day the copy was made.
  final DateTime day;
  final DateTime? modifiedTime;
  const BackupCopy(this.id, this.day, this.modifiedTime);
}
