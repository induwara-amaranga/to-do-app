import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/services/clipboard_task.dart';
import 'package:to_do_app/services/notification_service.dart';
import 'package:to_do_app/services/task_creator.dart';

/// AI add from the widget, without opening the app: ClipboardAddActivity
/// (Kotlin) reads the copied text and hands it to `widgetTapped`, which runs
/// [BackgroundSync.runAiAdd]: the running app does the work if it is alive,
/// otherwise a background run opens the database. Either way [add] reads the
/// text (AI, or the local parser as a fallback), saves the task and posts a
/// notification saying what was added.
class AiAddService {
  /// Notification id of the "Added ..." message (a new one replaces it).
  static const notificationId = 900010;

  static Future<({Task task, ClipboardTaskResult result})> add(
    ToDoDataBase db,
    String text, {
    bool notify = true,
  }) async {
    final result = await ClipboardTask.build(
      text,
      settings: db.settings,
      categories: db.categories,
    );
    final task = await TaskCreator.add(db, result.details);
    if (notify) {
      final l = AppStrings.current;
      await NotificationService.showMessage(
        id: notificationId,
        title: l.aiAddLabel,
        body:
            result.usedAi
                ? l.aiAddDone(result.name)
                : l.aiAddDoneWithoutAi(result.name),
      );
    }
    return (task: task, result: result);
  }
}
