import 'dart:async';
import 'dart:ui';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Crash reporting through Firebase Crashlytics.
///
/// Firebase starts in the background after the first frame (see
/// `FirebaseSetup`), so the error handlers are installed first, in `main()`
/// ([installHandlers]), and errors that happen before Firebase is ready wait
/// in a small queue until [attach] is called. Without a Firebase project
/// (`flutterfire configure` not run) [attach] is never called and nothing
/// leaves the phone.
///
/// Debug builds never send reports. Only the error, its stack trace and
/// device/app info are sent: no task names, notes or other personal data.
class CrashReporting {
  static FirebaseCrashlytics? _crashlytics;
  static final List<_Pending> _pending = [];
  static const _maxPending = 20;

  /// True once reports go to Crashlytics.
  static bool get enabled => _crashlytics != null;

  /// Call once in `main()`, right after
  /// `WidgetsFlutterBinding.ensureInitialized()`: catches Flutter framework
  /// errors and uncaught async errors from the very start.
  static void installHandlers() {
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      previous?.call(details); // keeps the red screen / console output
      _record(details.exception, details.stack, fatal: true, details: details);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      _record(error, stack, fatal: true);
      return true;
    };
  }

  /// Called by `FirebaseSetup` once Firebase is running: turns reporting on
  /// (release builds only) and sends the errors queued so far.
  static Future<void> attach() async {
    final c = FirebaseCrashlytics.instance;
    await c.setCrashlyticsCollectionEnabled(kReleaseMode);
    _crashlytics = c;
    final queued = List.of(_pending);
    _pending.clear();
    for (final p in queued) {
      await _send(p.error, p.stack, fatal: p.fatal, details: p.details);
    }
  }

  /// Reports an error that the app caught and recovered from (a failing
  /// start-up service, for example).
  static Future<void> report(Object error, StackTrace? stack) =>
      _record(error, stack, fatal: false);

  static Future<void> _record(
    Object error,
    StackTrace? stack, {
    required bool fatal,
    FlutterErrorDetails? details,
  }) async {
    if (_crashlytics == null) {
      if (_pending.length < _maxPending) {
        _pending.add(_Pending(error, stack, fatal, details));
      }
      return;
    }
    await _send(error, stack, fatal: fatal, details: details);
  }

  static Future<void> _send(
    Object error,
    StackTrace? stack, {
    required bool fatal,
    FlutterErrorDetails? details,
  }) async {
    try {
      if (details != null) {
        await _crashlytics!.recordFlutterFatalError(details);
      } else {
        await _crashlytics!.recordError(error, stack, fatal: fatal);
      }
    } catch (_) {
      // Reporting must never cause another error.
    }
  }

  /// Back to the state before [attach] (tests).
  @visibleForTesting
  static void reset() {
    _crashlytics = null;
    _pending.clear();
  }

  @visibleForTesting
  static int get pendingCount => _pending.length;
}

class _Pending {
  final Object error;
  final StackTrace? stack;
  final bool fatal;
  final FlutterErrorDetails? details;
  _Pending(this.error, this.stack, this.fatal, this.details);
}
