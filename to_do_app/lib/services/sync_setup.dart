import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/services/notification_service.dart';
import 'package:to_do_app/services/sync_problem.dart';
import 'package:to_do_app/sync/google_remote.dart';
import 'package:to_do_app/sync/local_remote.dart';
import 'package:to_do_app/sync/outlook_remote.dart';
import 'package:to_do_app/sync/sync_engine.dart';
import 'package:to_do_app/sync/sync_models.dart';

/// Builds the sync engine with the real calendars. Shared by the app and
/// background sync so both sync the same way.
class SyncSetup {
  static SyncEngine createEngine(ToDoDataBase db, {bool background = false}) {
    EventMarker.installId = db.installId;
    return SyncEngine(
      db: db,
      remotes: {
        'google': GoogleRemote(),
        'outlook': OutlookRemote(),
        'local': LocalRemote(mayAskPermission: !background),
      },
    )
      ..recordErrors = !background
      ..classifyError = classify
      ..cancelNotifications = (ids) async {
        for (final id in ids) {
          await NotificationService.cancelNotification(id);
        }
      };
  }

  /// The online service behind a provider key or one-way link key; null for
  /// the device calendar.
  static SyncService? serviceOf(String key) =>
      switch (OneWayCalendar.providerOf(key)) {
        'google' => SyncService.googleCalendar,
        'outlook' => SyncService.outlookCalendar,
        _ => null,
      };

  static ({String kind, String detail}) classify(String key, Object error) {
    final service = serviceOf(key);
    if (service == null) {
      final text = '$error';
      return (
        kind: text.toLowerCase().contains('permission')
            ? SyncProblemKind.missingPermission.name
            : SyncProblemKind.other.name,
        detail: text,
      );
    }
    final p = SyncProblem.classify(error, service);
    return (kind: p.kind.name, detail: p.detail.isEmpty ? '$error' : p.detail);
  }
}
