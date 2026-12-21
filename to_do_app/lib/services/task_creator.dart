import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/models/sub_task.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/services/notification_service.dart';
import 'package:to_do_app/sync/recurrence.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:uuid/uuid.dart';

/// Adds a task from the task sheet's details map without a screen: used by
/// AI add when it runs in the background. Reminders are scheduled without a
/// permission prompt (skipped if notifications are not allowed); calendars
/// pick the task up on the next sync, since it has no sync link yet.
class TaskCreator {
  static const _uuid = Uuid();

  /// The [Task] the sheet's [details] describe (not saved).
  static Task fromDetails(Map<String, dynamic> details, {String? id}) {
    final subtasks =
        (details['subTasks'] as List?)?.whereType<Map>().map(
          (m) => SubTask.fromMap(Map<String, dynamic>.from(m)),
        ) ??
        const <SubTask>[];
    final task = Task(
      name: details['taskName'] as String,
      note: details['taskNote'] as String?,
      dueDate: details['dueDate'] as String?,
      dueTime: details['dueTime'] as String?,
      category: details['taskCategory'] as String? ?? 'None',
      priority: details['taskPriority'] as String? ?? 'Medium',
      repeatType: details['repeatType'] as String?,
      reminderAmount: (details['remainderAmount'] as num?)?.toInt() ?? -1,
      reminderType: details['remainderType'] as String?,
      isStarred:
          details['isStarred'] == true || details['isStarred'] == 'true',
      createdAt: details['createdAt'] as String?,
      id: id ?? _uuid.v4(),
      subtasks: subtasks.toList(),
      completedAt: 'none',
    );
    final rule =
        RRule.tryParse(details['rrule'] as String?) ??
        RRule.fromRepeatType(details['repeatType'] as String?);
    if (rule != null) {
      task.rrule = rule.toString();
      task.repeatType = rule.repeatType;
      final due = RepeatSeries.dueUtc(task);
      task.seriesStart = due == null ? null : RepeatSeries.isoMinute(due);
    } else {
      task.repeatType = 'none';
    }
    return task;
  }

  /// Saves the task [details] describe and schedules its reminders.
  /// [scheduleReminders] is injectable for tests.
  static Future<Task> add(
    ToDoDataBase db,
    Map<String, dynamic> details, {
    Future<void> Function(Task task, ToDoDataBase db)? scheduleReminders,
  }) async {
    final task = fromDetails(details);
    await db.appendTask(task);
    try {
      await (scheduleReminders ?? NotificationService.scheduleTaskReminders)(
        task,
        db,
      );
    } catch (_) {
      // No permission or no plugin: the task is saved either way.
    }
    return task;
  }
}
