import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/services/notification_service.dart';

/// Schedules reminders again for tasks a calendar sync moved. The sync
/// engine cancels the old reminders and queues the task in
/// [ToDoDataBase.remindersToReschedule]; this runs after every sync and when
/// the app comes back to the foreground.
class ReminderRescheduler {
  static Future<void>? _running;

  /// [schedule] is injected for tests; it defaults to the real scheduler.
  static Future<int> run(
    ToDoDataBase db, {
    Future<void> Function(Task task, ToDoDataBase db)? schedule,
  }) async {
    // One run at a time: a sync finishing during a resume must not schedule
    // the same reminders twice.
    while (_running != null) {
      await _running;
    }
    final ids = db.remindersToReschedule;
    if (ids.isEmpty) return 0;
    var count = 0;
    final run = () async {
      final doSchedule = schedule ?? NotificationService.scheduleTaskReminders;
      for (final id in ids) {
        final task = db.toDoList.where((t) => t.id == id).firstOrNull;
        if (task == null) continue; // deleted since
        try {
          await doSchedule(task, db);
          count++;
        } catch (_) {
          // Not retried forever: a broken task must not block the queue.
        }
      }
      db.removeRemindersToReschedule(ids);
    }();
    _running = run;
    try {
      await run;
    } finally {
      _running = null;
    }
    return count;
  }
}
