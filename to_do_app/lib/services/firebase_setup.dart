import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:to_do_app/firebase_options.dart';
import 'package:to_do_app/services/ai_settings.dart';
import 'package:to_do_app/services/crash_reporting.dart';

/// Starts Firebase: AI (Firebase AI Logic), Crashlytics and Remote Config.
///
/// Runs in the background after the first frame (`_initServices` in
/// `main.dart`), like the other network services. Never throws: without a
/// Firebase project (`flutterfire configure` not run yet) or offline, the app
/// works as before and [ready] stays false.
class FirebaseSetup {
  static bool _ready = false;

  /// True once Firebase and App Check are running.
  static bool get ready => _ready;

  static Future<void>? _init;

  /// Safe to call more than once; later calls wait for the first.
  static Future<void> init() => _init ??= _start();

  static Future<void> _start() async {
    final FirebaseOptions options;
    try {
      options = DefaultFirebaseOptions.currentPlatform;
    } on UnsupportedError {
      return; // not configured yet (placeholder firebase_options.dart)
    }
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: options);
      }
      // First, so a failure below is reported too.
      await _quietly(CrashReporting.attach);
      // App Check proves requests come from this app, so nobody else can
      // spend the project's Gemini quota. Debug builds use the debug provider:
      // its token is printed in logcat on first run and must be added in the
      // Firebase console (App Check > Apps > Manage debug tokens).
      await FirebaseAppCheck.instance.activate(
        providerAndroid: kReleaseMode
            ? const AndroidPlayIntegrityProvider()
            : const AndroidDebugProvider(),
        providerApple: kReleaseMode
            ? const AppleDeviceCheckProvider()
            : const AppleDebugProvider(),
      );
      _ready = true;
    } catch (_) {
      _init = null; // allow a retry, e.g. when the AI button is pressed
      rethrow; // AppStartup.guard swallows it
    }
    // Separate from AI start-up: if it fails, AI runs on the built-in defaults.
    await _quietly(AiSettings.attach);
  }

  static Future<void> _quietly(Future<void> Function() step) async {
    try {
      await step();
    } catch (e, st) {
      await CrashReporting.report(e, st);
    }
  }
}
