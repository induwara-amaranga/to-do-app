// Generated from android/app/google-services.json (same values
// `flutterfire configure` writes). Firebase project: to-do-app-a294b.
// Only Android is configured; other platforms throw, and FirebaseSetup then
// leaves the AI features off ("AI isn't set up").

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError(
      'Firebase is only configured for Android: run `flutterfire configure` '
      'to add other platforms.',
    );
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB5T8gKsxDdNHZznYRQ7H2XkpFzJ-_F_-4',
    appId: '1:746097430886:android:e8ba09e1fda02f457278a7',
    messagingSenderId: '746097430886',
    projectId: 'to-do-app-a294b',
    storageBucket: 'to-do-app-a294b.firebasestorage.app',
  );
}
