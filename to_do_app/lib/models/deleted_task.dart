import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/models/task.dart';

/// A task in the Recently deleted bin. Kept for [ToDoDataBase.binDays] days,
/// then removed for good.
class DeletedTask {
  final Task task;

  /// When it was deleted (UTC).
  final DateTime deletedAt;

  /// Where the delete came from: 'app', or the calendar that deleted it
  /// ('google', 'outlook', 'local calendar').
  final String from;

  const DeletedTask({
    required this.task,
    required this.deletedAt,
    this.from = 'app',
  });

  /// Plain map for the `deletedTasks` box. Uses [Task.toMap], so the stored
  /// copy holds every user field but no device-only ids (reminder ids are
  /// cancelled on delete; calendar links are made again on restore).
  Map<String, dynamic> toMap() => {
    'task': task.toMap(),
    'deletedAt': deletedAt.toUtc().toIso8601String(),
    'from': from,
  };

  /// Null for a damaged record.
  static DeletedTask? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final task = Task.fromMap(raw['task']);
    final at = DateTime.tryParse(raw['deletedAt'] as String? ?? '');
    if (task == null || at == null) return null;
    return DeletedTask(
      task: task,
      deletedAt: at.toUtc(),
      from: raw['from'] is String ? raw['from'] as String : 'app',
    );
  }

  /// Human label for [from], e.g. "Deleted in Google Calendar".
  /// In the app's current language ([AppStrings]).
  String get fromLabel => switch (from) {
    'google' => AppStrings.current.screensDeletedInGoogle,
    'outlook' => AppStrings.current.screensDeletedInOutlook,
    'local calendar' => AppStrings.current.screensDeletedInPhone,
    _ => AppStrings.current.screensDeletedInApp,
  };
}
