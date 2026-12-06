import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Crash reporting through Sentry.
///
/// Off unless a DSN is given at build time:
///
///   `flutter build apk --dart-define=SENTRY_DSN=https://KEY@ORG.ingest.sentry.io/ID`
///
/// Without one nothing is initialised and nothing leaves the phone, so local
/// development, tests and builds without a DSN behave exactly as before.
/// Task names, notes and other personal data are never attached: only the
/// error, its stack trace and device/app info.
class CrashReporting {
  static const dsn = String.fromEnvironment('SENTRY_DSN');

  static bool get enabled => dsn.isNotEmpty;

  /// Call once in `main()`, right after `WidgetsFlutterBinding.ensureInitialized()`,
  /// so errors during start-up are caught too. Installs handlers for Flutter
  /// framework errors and uncaught async errors.
  static Future<void> init() async {
    if (!enabled) return;
    try {
      await SentryFlutter.init((o) {
        o.dsn = dsn;
        o.environment = kReleaseMode ? 'production' : 'debug';
        o.sendDefaultPii = false; // no IP address or user details
        o.attachScreenshot = false; // screens show the user's tasks
        o.attachViewHierarchy = false; // so do widget texts
        o.tracesSampleRate = 0; // errors only, no performance tracing
      });
    } catch (_) {
      // Reporting must never stop the app from starting.
    }
  }

  /// Reports an error that the app caught and recovered from (a failing
  /// start-up service, for example). Does nothing when reporting is off.
  static Future<void> report(Object error, StackTrace? stack) async {
    if (!enabled) return;
    try {
      await Sentry.captureException(error, stackTrace: stack);
    } catch (_) {}
  }
}
