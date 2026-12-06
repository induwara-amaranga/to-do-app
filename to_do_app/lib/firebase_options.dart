// PLACEHOLDER: replaced by `flutterfire configure`.
//
// Until the Firebase project is set up, this file makes the app build and run
// without Firebase: `currentPlatform` throws, FirebaseSetup catches it, and
// the AI features show "AI is not set up yet" instead of crashing.
//
// To create the real file (run inside to_do_app/):
//   dart pub global activate flutterfire_cli
//   flutterfire configure
// It overwrites this file; commit the generated version.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw UnsupportedError(
    'Firebase is not configured yet: run `flutterfire configure`.',
  );
}
