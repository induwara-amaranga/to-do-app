import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/sync/sync_engine.dart';

/// Entry point screens use after changing tasks.
///
/// It no longer pushes to each calendar itself (that fan-out stopped at the
/// first calendar that failed, and pushed blindly). Changes are picked up by
/// [SyncEngine], which compares every task with what each calendar last
/// agreed on and fixes whichever side is behind, retrying anything that
/// failed on the next run.
class CordinateCalendars {
  static void _request() {
    if (SyncEngine.isInstalled) SyncEngine.instance.requestSync();
  }

  /// A task was created or edited.
  static Future<void> addUpdateTaskToCalendars(ToDoDataBase db, Task task) async =>
      _request();

  /// A task was deleted (after its Undo window closed).
  static Future<void> deleteTaskFromCalendars(ToDoDataBase db, Task task) async {
    db.pendingDeleteIds.remove(task.id);
    _request();
  }
}
