import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/services/calendar_import.dart';
import 'package:to_do_app/services/ics_reader.dart';
import 'package:to_do_app/services/notification_service.dart';
import 'package:to_do_app/sync/sync_models.dart';

/// "Import (.ics)": reads a calendar export with [IcsReader] and adds its
/// events through [CalendarImport], like importing from a calendar. Each
/// event keeps its own repeat rule; the page's options (category, priority,
/// reminder, star) apply to every task.
class ImportFromIcsService {
  /// Lets the user pick an .ics file and reads its events. Null when no file
  /// was picked.
  static Future<List<RemoteEvent>?> pickAndRead() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['ics'],
    );
    final path = result?.files.single.path;
    if (path == null) return null;
    return IcsReader.parse(await File(path).readAsString());
  }

  static Future<ImportSummary> importEvents(
    ToDoDataBase db,
    List<RemoteEvent> events, {
    required String priority,
    required String category,
    required int reminderAmount,
    required String reminderType,
    required bool isStarred,
    Future<void> Function(Task task, ToDoDataBase db)? scheduleReminders,
  }) async {
    final summary = await CalendarImport.importEvents(
      db,
      events,
      source: 'ics',
      calendarId: 'ics',
      customize: (t) {
        t.priority = priority;
        t.category = category;
        t.isStarred = isStarred;
        t.reminderAmount = reminderType == 'none' ? -1 : reminderAmount;
        t.reminderType = reminderType;
      },
    );
    if (reminderType != 'none') {
      for (final t in summary.tasks) {
        try {
          await (scheduleReminders ?? NotificationService.scheduleTaskReminders)(
            t,
            db,
          );
        } catch (_) {
          // No permission or no plugin: the task is saved either way.
        }
      }
    }
    return summary;
  }
}
