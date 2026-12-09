import 'dart:convert';

import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/models/task.dart';
import 'package:uuid/uuid.dart';

/// What a backup holds: the user's tasks and categories. Nothing tied to
/// one device (calendar links and choices, notification ids, ringtones,
/// the install id) is included, so a backup can be restored on any phone.
class BackupData {
  final List<Task> tasks;
  final List<String> categories;
  final List<String> hidingCategories;
  final DateTime? exportedAt;

  const BackupData({
    required this.tasks,
    required this.categories,
    required this.hidingCategories,
    this.exportedAt,
  });
}

/// Turns the database into a backup file and back. Pure: no plugins, so it
/// is unit-tested; [DriveBackup] moves the file to and from Google Drive.
class BackupCodec {
  static const format = 'todo-app-backup';
  static const version = 1;

  static String encode(ToDoDataBase db, {DateTime? nowUtc}) => jsonEncode({
    'format': format,
    'version': version,
    'exportedAt': (nowUtc ?? DateTime.now().toUtc()).toIso8601String(),
    'tasks': [for (final t in db.toDoList) t.toMap()],
    'categories': db.categories,
    'hidingCategories': db.hidingCategories,
  });

  /// Throws [FormatException] if [text] is not a backup this app can read.
  static BackupData decode(String text) {
    final Object? raw;
    try {
      raw = jsonDecode(text);
    } on FormatException {
      throw const FormatException('The backup file is damaged.');
    }
    if (raw is! Map || raw['format'] != format) {
      throw const FormatException('This is not a To-Do backup file.');
    }
    final m = raw;
    if ((m['version'] as num? ?? 0) > version) {
      throw const FormatException(
        'This backup was made by a newer version of the app. Update the app first.',
      );
    }
    final tasks = (m['tasks'] as List? ?? const [])
        .map(Task.fromMap)
        .whereType<Task>()
        .toList();
    List<String> strs(String k) =>
        (m[k] as List? ?? const []).whereType<String>().toList();
    return BackupData(
      tasks: tasks,
      categories: strs('categories'),
      hidingCategories: strs('hidingCategories'),
      exportedAt: DateTime.tryParse(m['exportedAt'] as String? ?? ''),
    );
  }

  /// Replaces the tasks and categories with [data]. Returns the notification
  /// ids that must be cancelled (reminders of the replaced tasks, and any
  /// still scheduled for the restored ones); the caller then schedules the
  /// restored tasks' reminders afresh.
  ///
  /// Calendar links are kept: tasks the backup doesn't have are deleted from
  /// the synced calendars on the next sync, restored ones are written back
  /// (the restore counts as the newest change), and calendars that lost
  /// their links match events by task id, so nothing is duplicated.
  static Future<List<int>> restore(ToDoDataBase db, BackupData data) async {
    final cancel = <int>{
      for (final t in db.toDoList) ...t.notificationIds,
      for (final t in data.tasks) ...t.notificationIds,
    };
    final now = DateTime.now().toUtc().toIso8601String();
    for (final t in data.tasks) {
      t.notificationIds = [];
      t.remoteEventIds = ['', '', ''];
      t.updatedAt = now;
    }
    // Restored ids must be unique, or one would overwrite another on disk.
    final seen = <String>{};
    final tasks = [for (final t in data.tasks) if (seen.add(t.id)) t]
      ..sort((a, b) => a.order.compareTo(b.order));

    // Tasks the backup doesn't have go to Recently deleted, so restoring
    // the wrong backup can be undone.
    final kept = {for (final t in tasks) t.id};
    await db.addToBin(db.toDoList.where((t) => !kept.contains(t.id)));

    db.pendingDeleteIds.clear();
    db.toDoList
      ..clear()
      ..addAll(tasks);
    await db.saveToDoList();

    // Very old backups stored one copy per occurrence of a repeating task.
    if (tasks.any((t) => t.source == 'repeat')) {
      await db.migrateToSeriesAndLinks();
    }

    if (data.categories.isNotEmpty) {
      db.categories = List.of(data.categories);
      db.saveCategories();
    }
    db.hidingCategories = List.of(data.hidingCategories);
    db.saveHidingCategories();
    db.dataRevision++;
    return cancel.toList();
  }

  /// Tasks and categories from an old "mybox" backup (the positional format
  /// used before typed models). [read] gets a key of that box.
  static BackupData fromLegacyBox(Object? Function(String key) read) {
    final rows = read('TODOLIST');
    final cats = read('CATEGORIES');
    return BackupData(
      tasks: [
        if (rows is List)
          for (final r in rows.whereType<List>())
            Task.fromList(List<dynamic>.from(r))
              ..id = r.length > 12 && r[12] is String && (r[12] as String).isNotEmpty
                  ? r[12] as String
                  : const Uuid().v4(),
      ],
      categories: cats is List ? cats.whereType<String>().toList() : const [],
      hidingCategories: const [],
    );
  }
}
