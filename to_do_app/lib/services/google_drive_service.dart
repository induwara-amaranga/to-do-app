import 'dart:convert';
import 'dart:io';

import 'package:googleapis/drive/v3.dart' as drive;
import 'package:to_do_app/services/google_sign.dart';
import 'package:to_do_app/services/sync_problem.dart';

/// Google Drive access for backups. Uses the drive.file scope: the app sees
/// only the folder and files it created itself.
///
/// Layout: one folder "ToDoListData" holding one file "todo_backup.json",
/// updated in place on every backup (never a new copy each time).
class GoogleDriveService {
  static const folderName = 'ToDoListData';
  static const backupFileName = 'todo_backup.json';

  /// Written by very old versions (the whole positional "mybox" database).
  static const legacyFileName = 'mybox.hive';

  static const _folderMime = 'application/vnd.google-apps.folder';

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
