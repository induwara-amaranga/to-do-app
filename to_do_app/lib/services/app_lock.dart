import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:to_do_app/l10n/l10n.dart';

/// Wraps the phone's own lock (fingerprint, face, or the screen-lock PIN,
/// pattern or password) for the optional App lock. The app keeps no PIN of
/// its own: the phone's screen lock is the fallback when biometrics fail.
class AppLock {
  static final LocalAuthentication _auth = LocalAuthentication();

  /// Replaced in tests.
  @visibleForTesting
  static Future<bool> Function(String reason)? authenticateOverride;
  @visibleForTesting
  static Future<bool> Function()? isSupportedOverride;

  /// How long the app may be in the background before it locks again. Short
  /// trips (the file picker, share sheet, Google sign-in, the unlock prompt
  /// itself) don't lock it.
  static const relockAfter = Duration(minutes: 1);

  /// Whether this phone has a screen lock or biometrics to ask for.
  static Future<bool> isSupported() async {
    if (isSupportedOverride != null) return isSupportedOverride!();
    if (kIsWeb) return false;
    try {
      return await _auth.isDeviceSupported();
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Shows the phone's unlock prompt. True if the user passed it.
  /// [reason] defaults to "Unlock your tasks" in the app's language.
  static Future<bool> authenticate({String? reason}) async {
    reason ??= AppStrings.current.settingsUnlockPrompt;
    if (authenticateOverride != null) return authenticateOverride!(reason);
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException catch (e) {
      debugPrint('App lock: ${e.code}');
      return false;
    } on PlatformException catch (e) {
      debugPrint('App lock: ${e.code}');
      return false;
    }
  }
}
