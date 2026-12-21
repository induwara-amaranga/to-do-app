> Documentation index: https://firebase.google.com/docs/ai-logic/llms.txt

This guide shows you how to get started making calls to the Gemini API
directly from your app using the Firebase AI Logic client SDKs
for your chosen platform.

## Prerequisites

### Swift

This guide assumes that you're familiar with using Xcode to develop apps for
Apple platforms (like iOS).

Make sure that your development environment and Apple platforms app meet
these requirements:

- Xcode 26.2 or higher
- Your app targets iOS 15 or higher, or macOS 12 or higher

### Kotlin

This guide assumes that you're familiar with using Android Studio to develop
apps for Android.

Make sure that your development environment and Android app meet these
requirements:

- Android Studio (latest version)
- Your app targets API level 24 (Nougat) or higher

### Java

This guide assumes that you're familiar with using Android Studio to develop
apps for Android.

Make sure that your development environment and Android app meet these
requirements:

- Android Studio (latest version)
- Your app targets API level 24 (Nougat) or higher

### Web

This guide assumes that you're familiar with using JavaScript to develop
web apps. This guide is framework-independent.

Make sure that your development environment and web app meet these
requirements:

- *(Optional)* Node.js
- Modern web browser

### Dart

This guide assumes that you're familiar with developing apps with Flutter.

Make sure that your development environment and Flutter app meet these
requirements:

- Dart 3.2.0+

### Unity

This guide assumes that you're familiar with developing games with Unity.

Make sure that your development environment and Unity game meet these
requirements:

- Unity Editor 2022 LTS (2022.3) or newer

### Check out helpful resources

### Swift

#### Try out the quickstart app

Use the quickstart app to try out the SDK quickly and see a complete
implementation of various use cases. Or use the quickstart app if you don't
have your own Apple platforms app. To use the quickstart app, you'll need to
[connect it to a Firebase project](https://firebase.google.com/docs/ai-logic/get-started.md.txt#set-up-firebase).

[Go to the quickstart app](https://github.com/firebase/quickstart-ios/tree/main/firebaseai)

#### Watch a video tutorial

[Video](https://www.youtube.com/watch?v=ukyUxcXlwaI)

This video demonstrates how to get started with Firebase AI Logic by
building a real-world AI-powered meal planning app that generates recipes from
a text prompt.

You can also download and explore the codebase for the app in the video.

[View the codebase for the video's app](https://github.com/FirebaseExtended/firebase-video-samples/tree/main/firebase-ai-friendly-meals/apple)

<br />


<br />

### Kotlin

#### Try out the quickstart app

Use the quickstart app to try out the SDK quickly and see a complete
implementation of various use cases. Or use the quickstart app if you don't
have your own Android app. To use the quickstart app, you'll need to
[connect it to a Firebase project](https://firebase.google.com/docs/ai-logic/get-started.md.txt#set-up-firebase).

[Go to the quickstart app](https://github.com/firebase/quickstart-android/tree/master/firebase-ai)

#### Watch a video tutorial

[Video](https://www.youtube.com/watch?v=0UoReIOwC-Q)

This video demonstrates how to get started with Firebase AI Logic by
building a real-world AI-powered meal planning app that generates recipes from
a text prompt.

You can also download and explore the codebase for the app in the video.

[View the codebase for the video's app](https://github.com/FirebaseExtended/firebase-video-samples/tree/main/firebase-ai-friendly-meals/android)

<br />


<br />

### Java

#### Try out the quickstart app

Use the quickstart app to try out the SDK quickly and see a complete
implementation of various use cases. Or use the quickstart app if you don't
have your own Android app. To use the quickstart app, you'll need to
[connect it to a Firebase project](https://firebase.google.com/docs/ai-logic/get-started.md.txt#set-up-firebase).

[Go to the quickstart app](https://github.com/firebase/quickstart-android/tree/master/firebase-ai)

#### Watch a video tutorial

[Video](https://www.youtube.com/watch?v=0UoReIOwC-Q)

This video demonstrates how to get started with Firebase AI Logic by
building a real-world AI-powered meal planning app that generates recipes from
a text prompt.^**\***^

You can also download and explore the codebase for the app in the video.

[View the codebase for the video's app](https://github.com/FirebaseExtended/firebase-video-samples/tree/main/firebase-ai-friendly-meals/android)

^**\*** *This video and its app are in Kotlin, but they can still
help Java developers understand the basics about how to get started with
Firebase AI Logic.*^

### Web

#### Try out the quickstart app

Use the quickstart app to try out the SDK quickly and see a complete
implementation of various use cases. Or use the quickstart app if you don't
have your own web app. To use the quickstart app, you'll need to
[connect it to a Firebase project](https://firebase.google.com/docs/ai-logic/get-started.md.txt#set-up-firebase).

[Go to the quickstart app](https://github.com/firebase/quickstart-js/tree/master/ai/ai-react-app)

### Dart

#### Try out the quickstart app

Use the quickstart app to try out the SDK quickly and see a complete
implementation of various use cases. Or use the quickstart app if you don't
have your own Flutter app. To use the quickstart app, you'll need to
[connect it to a Firebase project](https://firebase.google.com/docs/ai-logic/get-started.md.txt#set-up-firebase).

[Go to the quickstart app](https://github.com/firebase/flutterfire/tree/main/packages/firebase_ai/firebase_ai/example)

#### Watch a video tutorial

[Video](https://www.youtube.com/watch?v=LEG50u4nwRc)

This video demonstrates how to get started with Firebase AI Logic by
building a real-world AI-powered meal planning app that generates recipes from
a text prompt.

You can also download and explore the codebase for the app in the video.

[View the codebase for the video's app](https://github.com/FirebaseExtended/firebase-video-samples/tree/main/firebase-ai-friendly-meals/flutter)

<br />


<br />

### Unity

#### Try out the quickstart app

Use the quickstart app to try out the SDK quickly and see a complete
implementation of various use cases. Or use the quickstart app if you don't
have your own Unity game. To use the quickstart app, you'll need to
[connect it to a Firebase project](https://firebase.google.com/docs/ai-logic/get-started.md.txt#set-up-firebase).

[Go to the quickstart app](https://github.com/firebase/quickstart-unity/tree/master/firebaseai/testapp)

## **Step 1**: Set up a Firebase project and enable APIs

1. Sign into the [Firebase console](https://console.firebase.google.com/),
   and then select your Firebase project.

   <br />

   Don't already have a Firebase project?

   <br />

   If you don't already have a Firebase project, click the button to create a
   new Firebase project, and then use either of the following options:
   - **Option 1** : Create a wholly new Firebase project (and its underlying
     Google Cloud project automatically) by entering a new project name in the
     first step of the workflow.

   - **Option 2** : "Add Firebase" to an existing Google Cloud project by
     clicking **Add Firebase to Google Cloud project** (at bottom of page).
     In the first step of the workflow, start entering the **project name** of
     the existing project, and then select the project from the displayed list.

   Complete the remaining steps of the on-screen workflow to create a Firebase
   project. Note that when prompted, you do ***not*** need to set up
   Google Analytics to use the Firebase AI Logic SDKs.

   <br />

   <br />

2. In the Firebase console, go to **AI Services** \>
   [**AI Logic**](https://console.firebase.google.com/project/_/ailogic/?useAutoProject=true).

3. Click **Get started** to launch a guided workflow that helps you set up the
   [required APIs](https://firebase.google.com/docs/ai-logic/faq-and-troubleshooting.md.txt#required-apis)
   and resources for your project.

4. If prompted, follow the on-screen instructions to register your app and add
   your Firebase configuration to your app.

5. When asked to choose a "Gemini API provider", we recommend selecting the
   **Gemini Developer API**, which lets you get started quickly at no cost.

   At any point later, you can always
   [set up the Agent Platform Gemini API (formerly Vertex AI)](https://console.firebase.google.com/project/_/ailogic?openVertexAiOnboarding=true&useAutoProject=true)
   (and its requirement for billing).
6. Continue in the workflow to set up the required APIs and associated services
   for Firebase AI Logic.

   This stage of the workflow automatically
   [enforces Firebase App Check for AI Logic](https://firebase.google.com/docs/ai-logic/app-check.md.txt),
   which is a *critical* service to help protect the Gemini API when it's
   directly accessed from your app. As part of getting started (see steps later
   in this guide), you'll need to configure the App Check *debug provider*
   for local development when App Check is enforced.

   > [!NOTE]
   > **Note:** To release your app's AI feature to end users, you need to [register your app with a production App Check attestation provider](https://firebase.google.com/docs/ai-logic/app-check.md.txt) so that they can use the feature when App Check is enforced.

7. Continue to the next step in this guide to add the required SDKs to your
   app.

## **Step 2**: Add the required SDKs

With your Firebase project set up and the required APIs enabled
(see previous step), you can now add the required SDKs to your app.

### Swift

Use Swift Package Manager to install and manage Firebase dependencies.
Learn about [other installation options](https://firebase.google.com/docs/ios/installation-methods.md.txt), if
needed.

The Firebase AI Logic library provides access to the APIs for interacting
with Gemini models. The library is included as part of the
Firebase SDK for Apple platforms (`firebase-ios-sdk`).

If you're already using Firebase, then make sure your Firebase package is
v12.5.0 or later.

1. In Xcode, with your app project open, navigate to
   **File \> Add Package Dependencies**.

2. When prompted, add the Firebase Apple platforms SDK repository:

       https://github.com/firebase/firebase-ios-sdk

3. Select the latest SDK version.

4. Select the **`FirebaseAILogic`** library and the
   **`FirebaseAppCheck`** library.

When finished, Xcode will automatically begin resolving and downloading your
dependencies in the background.

### Kotlin

The Firebase AI Logic SDK for Android (`firebase-ai`) provides
access to the APIs for interacting with Gemini models.

In your **module (app-level) Gradle file**
(like `<project>/<app-module>/build.gradle.kts`),
add the dependencies for the Firebase AI Logic and App Check libraries
for Android. We recommend using the
[Firebase Android BoM](https://firebase.google.com/docs/android/learn-more.md.txt#bom)
to control library versioning.

```groovy
dependencies {
  // ... other androidx dependencies

  // Import the BoM for the Firebase platform
  implementation(platform("com.google.firebase:firebase-bom:35.3.0"))

  // Add the dependencies for the Firebase AI Logic and App Check libraries
  // When using the BoM, you don't specify versions in Firebase library dependencies
  implementation("com.google.firebase:firebase-ai")
  implementation("com.google.firebase:firebase-appcheck-debug")
}
```

By using the [Firebase Android BoM](https://firebase.google.com/docs/android/learn-more.md.txt#bom),
your app will always use compatible versions of Firebase Android libraries.


*(Alternative)*
Add Firebase library dependencies *without* using the BoM

<br />

If you choose not to use the Firebase BoM, you must specify each
Firebase library version in its dependency line.

**Note that if you use *multiple* Firebase libraries in your app, we
strongly recommend using the BoM to manage library versions, which
ensures that all versions are compatible.**

```groovy
dependencies {
  // Add the dependencies for the Firebase AI Logic and App Check libraries
  // When NOT using the BoM, you must specify versions in Firebase library dependencies
  implementation("com.google.firebase:firebase-ai:18.3.0")
  implementation("com.google.firebase:firebase-appcheck-debug:20.1.1")
}
```

<br />

<br />

### Java

The Firebase AI Logic SDK for Android (`firebase-ai`) provides
access to the APIs for interacting with Gemini models.

In your **module (app-level) Gradle file**
(like `<project>/<app-module>/build.gradle.kts`),
add the dependencies for the Firebase AI Logic and App Check libraries
for Android. We recommend using the
[Firebase Android BoM](https://firebase.google.com/docs/android/learn-more.md.txt#bom)
to control library versioning.

For Java, you need to add two additional libraries.

```groovy
dependencies {
  // ... other androidx dependencies

  // Import the BoM for the Firebase platform
  implementation(platform("com.google.firebase:firebase-bom:35.3.0"))

  // Add the dependencies for the Firebase AI Logic and App Check libraries
  // When using the BoM, you don't specify versions in Firebase library dependencies
  implementation("com.google.firebase:firebase-ai")
  implementation("com.google.firebase:firebase-appcheck-debug")

  // Required for one-shot operations (to use `ListenableFuture` from Guava Android)
  implementation("com.google.guava:guava:31.0.1-android")

  // Required for streaming operations (to use `Publisher` from Reactive Streams)
  implementation("org.reactivestreams:reactive-streams:1.0.4")
}
```

By using the [Firebase Android BoM](https://firebase.google.com/docs/android/learn-more.md.txt#bom),
your app will always use compatible versions of Firebase Android libraries.


*(Alternative)*
Add Firebase library dependencies *without* using the BoM

<br />

If you choose not to use the Firebase BoM, you must specify each
Firebase library version in its dependency line.

**Note that if you use *multiple* Firebase libraries in your app, we
strongly recommend using the BoM to manage library versions, which
ensures that all versions are compatible.**

```groovy
dependencies {
  // Add the dependencies for the Firebase AI Logic and App Check libraries
  // When NOT using the BoM, you must specify versions in Firebase library dependencies
  implementation("com.google.firebase:firebase-ai:18.3.0")
  implementation("com.google.firebase:firebase-appcheck-debug:20.1.1")
}
```

<br />

<br />

### Web

The Firebase AI Logic library provides access to the APIs for interacting
with Gemini models. The library is included as part of the
Firebase JavaScript SDK for Web.

1. Install the Firebase JS SDK for Web using npm:

   ```console
   npm install firebase
   ```
2. Initialize Firebase in your app:

   ```javascript
   import { initializeApp } from "firebase/app";
   import { initializeAppCheck, DebugProvider } from "firebase/app-check";

   // TODO(developer) Replace the following with your app's Firebase configuration
   // See: https://firebase.google.com/docs/web/learn-more#config-object
   const firebaseConfig = {
     // ...
   };

   // Initialize FirebaseApp
   const firebaseApp = initializeApp(firebaseConfig);
   ```

### Dart

The Firebase AI Logic plugin for Flutter (`firebase_ai`) provides
access to the APIs for interacting with Gemini models.

1. From your Flutter project directory, run the following command to
   install the Firebase AI Logic and App Check plugins:

   ```bash
   flutter pub add firebase_ai firebase_app_check
   ```
2. In your `lib/main.dart` file, import the
   Firebase AI Logic and App Check plugins:

   ```dart
   import 'package:firebase_core/firebase_core.dart';
   import 'package:firebase_ai/firebase_ai.dart';
   import 'package:firebase_app_check/firebase_app_check.dart';
   import 'firebase_options.dart';
   ```
3. Also in your `lib/main.dart` file, make sure that you've initialized
   Firebase using the `DefaultFirebaseOptions` object exported by the
   configuration file:

   ```dart
   await Firebase.initializeApp(
     options: DefaultFirebaseOptions.currentPlatform,
   );
   ```
4. Rebuild your Flutter application:

   ```bash
   flutter run
   ```

### Unity

1. Download the [Firebase Unity SDK](https://firebase.google.com/download/unity), then extract the SDK somewhere
   convenient.

   The Firebase Unity SDK is not platform-specific.
2. In your open Unity project, navigate to
   **Assets** \> **Import Package** \> **Custom Package**.

3. From the extracted SDK, select the `FirebaseAI` and `FirebaseAppCheck`
   packages.

4. In the *Import Unity Package* window, click **Import**.

## **Step 3** : Configure the App Check debug provider for local development

During the guided setup workflow in the Firebase console, Firebase
automatically enforces Firebase App Check for Firebase AI Logic to help
protect the Gemini API.

For **local development** , you can set up the App Check *debug provider* and
still keep App Check enforced for Firebase AI Logic.

> [!IMPORTANT]
> **Important:** Make sure that App Check is enforced for Firebase AI Logic. In the Firebase console, go to the **Security** \> **App Check** \> [**APIs** tab](https://console.firebase.google.com/project/_/appcheck/apps/products/?useAutoProject=true), and then find the row for Firebase AI Logic. If it says `Unenforced`, then follow the [instructions to enforce App Check yourself](https://firebase.google.com/docs/ai-logic/app-check.md.txt#set-up-app-check).

### Swift

Here's how to use the debug provider while running your app in a simulator
interactively (for example, during local development):

1. In your Xcode project, import `FirebaseAppCheck` and initialize
   App Check with the debug provider factory *before* you configure
   `Firebase`.

   ```swift
   import SwiftUI
   import FirebaseCore
   import FirebaseAppCheck

   @main
   struct YourApp: App {
     init() {
       let providerFactory = AppCheckDebugProviderFactory()
   AppCheck.setAppCheckProviderFactory(providerFactory)
       FirebaseApp.configure()
     }

     var body: some Scene {
       WindowGroup {
         NavigationView {
           ContentView()
         }
       }
     }
   }
   ```
2. Obtain your debug token:

   1. Launch your app in the simulator or on your test device.

   2. Open the Xcode console and look for the App Check debug token.
      For example:

          <Warning> [AppCheckCore][I-GAC004001] App Check debug token: '123a4567-b89c-12d3-e456-789012345678'.

   3. Copy the token (for example, `123a4567-b89c-12d3-e456-789012345678`).

3. Register your debug token with App Check:

   1. In the Firebase console, go to the
      **Security** \> **App Check** \>
      [**Apps** tab](https://console.firebase.google.com/project/_/appcheck/apps/?useAutoProject=true).

   2. Find your app, click the overflow menu
      (), and then select
      **Manage debug tokens**.

   3. Follow the on-screen instructions to register your debug token.

For details about the debug provider (including how to get a new debug token),
see the
[official App Check docs](https://firebase.google.com/docs/app-check/ios/debug-provider.md.txt).

### Kotlin

Here's how to use the debug provider while running your app in an emulator
interactively (for example, during local development):

1. In your debug build, configure App Check to use the debug provider
   factory:

   ```kotlin
   Firebase.initialize(context = this)
   Firebase.appCheck.installAppCheckProviderFactory(
       DebugAppCheckProviderFactory.getInstance(),
   )
   ```
2. Obtain your debug token:

   1. Run your app in the emulator or on your test device.

   2. Look for the App Check debug token in your logs. For example:

          D DebugAppCheckProvider: Enter this debug secret into the allow list
          in the Firebase Console for your project: 123a4567-b89c-12d3-e456-789012345678

   3. Copy the token (for example, `123a4567-b89c-12d3-e456-789012345678`).

3. Register your debug token with App Check:

   1. In the Firebase console, go to the
      **Security** \> **App Check** \>
      [**Apps** tab](https://console.firebase.google.com/project/_/appcheck/apps/?useAutoProject=true).

   2. Find your app, click the overflow menu
      (), and then select
      **Manage debug tokens**.

   3. Follow the on-screen instructions to register your debug token.

For details about the debug provider (including how to get a new debug token),
see the
[official App Check docs](https://firebase.google.com/docs/app-check/android/debug-provider.md.txt).

### Java

Here's how to use the debug provider while running your app in an emulator
interactively (for example, during local development):

1. In your debug build, configure App Check to use the debug provider
   factory:

   ```java
   FirebaseApp.initializeApp(/*context=*/ this);
   FirebaseAppCheck firebaseAppCheck = FirebaseAppCheck.getInstance();
   firebaseAppCheck.installAppCheckProviderFactory(
           DebugAppCheckProviderFactory.getInstance());
   ```
2. Obtain your debug token:

   1. Run your app in the emulator or on your test device.

   2. Look for the App Check debug token in your logs. For example:

          D DebugAppCheckProvider: Enter this debug secret into the allow list
          in the Firebase Console for your project: 123a4567-b89c-12d3-e456-789012345678

   3. Copy the token (for example, `123a4567-b89c-12d3-e456-789012345678`).

3. Register your debug token with App Check:

   1. In the Firebase console, go to the
      **Security** \> **App Check** \>
      [**Apps** tab](https://console.firebase.google.com/project/_/appcheck/apps/?useAutoProject=true).

   2. Find your app, click the overflow menu
      (), and then select
      **Manage debug tokens**.

   3. Follow the on-screen instructions to register your debug token.

For details about the debug provider (including how to get a new debug token),
see the
[official App Check docs](https://firebase.google.com/docs/app-check/android/debug-provider.md.txt).

### Web

Here's how to use the debug provider while running your app from `localhost`
interactively (for example, during local development):

> [!WARNING]
> **Warning:** Do ***not*** try to enable `localhost` debugging by adding `localhost` to the allowed domains for reCAPTCHA. Doing so would allow anyone to run your app from their local machines!

1. In your debug build, enable debug mode by setting
   `self.FIREBASE_APPCHECK_DEBUG_TOKEN` to `true` before you initialize
   App Check. For example:

   ```javascript
   self.FIREBASE_APPCHECK_DEBUG_TOKEN = true;
   initializeAppCheck(app, { /* App Check options */ });
   ```
2. Visit your web app locally and open the browser's developer tools. In the
   debug console, you'll see a debug token:

       AppCheck debug token: "123a4567-b89c-12d3-e456-789012345678".
       You will need to safelist it in the Firebase console for it to work.

3. Register your debug token with App Check:

   1. In the Firebase console, go to the
      **Security** \> **App Check** \>
      [**Apps** tab](https://console.firebase.google.com/project/_/appcheck/apps/?useAutoProject=true).

   2. Find your app, click the overflow menu
      (), and then select
      **Manage debug tokens**.

   3. Follow the on-screen instructions to register your debug token.

For details about the debug provider (including how to get a new debug token),
see the
[official App Check docs](https://firebase.google.com/docs/app-check/web/debug-provider.md.txt).

### Dart

### iOS+

Here's how to use the debug provider while running your app in a simulator
interactively (for example, during local development):

1. Activate App Check with the debug provider right after you've
   initialized your Firebase app:

   ```dart
   import 'package:flutter/material.dart';
   import 'package:firebase_core/firebase_core.dart';

   // Import the firebase_app_check plugin
   import 'package:firebase_app_check/firebase_app_check.dart';

   Future<void> main() async {
     WidgetsFlutterBinding.ensureInitialized();
     await Firebase.initializeApp();
     await FirebaseAppCheck.instance.activate(
       // Set appleProvider to `AppleProvider.debug`
       appleProvider: AppleProvider.debug,
     );
     runApp(App());
   }
   ```
2. Enable debug logging in your Xcode project:

   1. Open **Product \> Scheme \> Edit scheme**.
   2. Select **Run** from the left menu, and then select the **Arguments** tab.
   3. In the **Arguments Passed on Launch** section, add `-FIRDebugEnabled`.
3. Obtain your debug token:

   1. Open `ios/Runner.xcworkspace` with Xcode and run your app in the
      simulator or on your test device.

   2. Open the Xcode console and look for the App Check debug token.
      For example:

          <Warning> [AppCheckCore][I-GAC004001] App Check debug token: '123a4567-b89c-12d3-e456-789012345678'.

   3. Copy the token (for example,
      `123a4567-b89c-12d3-e456-789012345678`).

4. Register your debug token with App Check:

   1. In the Firebase console, go to the
      **Security** \> **App Check** \>
      [**Apps** tab](https://console.firebase.google.com/project/_/appcheck/apps/?useAutoProject=true).

   2. Find your app, click the overflow menu
      (), and then select
      **Manage debug tokens**.

   3. Follow the on-screen instructions to register your debug token.

### Android

Here's how to use the debug provider while running your app in an emulator
interactively (for example, during local development):

1. Activate App Check with the debug provider right after you've
   initialized your Firebase app:

   ```dart
   import 'package:flutter/material.dart';
   import 'package:firebase_core/firebase_core.dart';

   // Import the firebase_app_check plugin
   import 'package:firebase_app_check/firebase_app_check.dart';

   Future<void> main() async {
     WidgetsFlutterBinding.ensureInitialized();
     await Firebase.initializeApp();
     await FirebaseAppCheck.instance.activate(
       // Set androidProvider to `AndroidProvider.debug`
       androidProvider: AndroidProvider.debug,
     );
     runApp(App());
   }
   ```
2. Obtain your debug token:

   1. Run your app in the emulator or on your test device.

   2. Look for the App Check debug token in your logs. For example:

          D DebugAppCheckProvider: Enter this debug secret into the allow list
          in the Firebase Console for your project: 123a4567-b89c-12d3-e456-789012345678

   3. Copy the token (for example,
      `123a4567-b89c-12d3-e456-789012345678`).

3. Register your debug token with App Check:

   1. In the Firebase console, go to the
      **Security** \> **App Check** \>
      [**Apps** tab](https://console.firebase.google.com/project/_/appcheck/apps/?useAutoProject=true).

   2. Find your app, click the overflow menu
      (), and then select
      **Manage debug tokens**.

   3. Follow the on-screen instructions to register your debug token.

### Web

Here's how to use the debug provider while running your app from
`localhost` interactively (for example, during local development):

> [!WARNING]
> **Warning:** Do ***not*** try to enable `localhost` debugging by adding `localhost` to the allowed domains for reCAPTCHA. Doing so would allow anyone to run your app from their local machines!

1. In the file `web/index.html`, enable debug mode by setting
   `self.FIREBASE_APPCHECK_DEBUG_TOKEN` to `true`:

   ```html
   <body>
     <script>
       self.FIREBASE_APPCHECK_DEBUG_TOKEN = true;
     </script>

     ...

   </body>
   ```
2. Run your web app locally and open the browser's developer tools. In
   the debug console, you'll see a debug token:

       AppCheck debug token: "123a4567-b89c-12d3-e456-789012345678".
       You will need to safelist it in the Firebase console for it to work.

   This token is stored locally in your browser and will be used whenever
   you use your app in the same browser on the same machine. If you want
   to use the token in another browser or on another machine, set
   `self.FIREBASE_APPCHECK_DEBUG_TOKEN` to the token string instead of
   `true`.
3. Register your debug token with App Check:

   1. In the Firebase console, go to the
      **Security** \> **App Check** \>
      [**Apps** tab](https://console.firebase.google.com/project/_/appcheck/apps/?useAutoProject=true).

   2. Find your app, click the overflow menu
      (), and then select
      **Manage debug tokens**.

   3. Follow the on-screen instructions to register your debug token.

For details about the debug provider (including how to get a new debug token),
see the
[official App Check docs](https://firebase.google.com/docs/app-check/flutter/debug-provider.md.txt).

### Unity

Here's how to use the debug provider while running your app in an emulator
interactively (for example, during local development):

1. In the Firebase console, create a debug token:

   1. In the Firebase console, go to the **Security** \> **App Check** \>
      [**Apps** tab](https://console.firebase.google.com/project/_/appcheck/apps/?useAutoProject=true).

   2. Find your app, click the overflow menu
      (), and then select
      **Manage debug tokens**.

   3. Follow the on-screen instructions to create a new debug token.

2. In your app's initialization code, add the following:

   ```c#
   using Firebase.AppCheck;

   void InitializeFirebase() {
     // Configure the Debug Provider factory with your debug token.
     DebugAppCheckProviderFactory.Instance.SetDebugToken("YOUR_DEBUG_TOKEN");

     // Set App Check to use the debug provider factory
     FirebaseAppCheck.SetAppCheckProviderFactory(
       DebugAppCheckProviderFactory.Instance);

     // Proceed to initialize Firebase as normal
   }
   ```

For details about the debug provider (including how to get a new debug token),
see the
[official App Check docs](https://firebase.google.com/docs/app-check/unity/debug-provider.md.txt).

> [!CAUTION]
> **Here are some critical points about the
> App Check *debug provider*:**
>
> - **Keep your debug token and debug build private.** Don't commit your debug token to a public repository, and don't ship your debug token or debug build in production builds of your app.
> - **Register your app with a production attestation provider before
>   releasing to end users.** You'll need to [set up a production attestation provider](https://firebase.google.com/docs/ai-logic/app-check.md.txt#configure-for-production) (like App Attest, Play Integrity, or reCAPTCHA Enterprise) so that your end-users can use your feature with App Check enforced.

## **Step 4**: Initialize the service and create a model instance


|---|
| *Click your Gemini API provider to view provider-specific content and code on this page.* <button value="dev" default="">Gemini Developer API</button> <button value="vertex">Agent Platform Gemini API</button> |

<br />

Before sending a prompt to a Gemini model,
initialize the service for your chosen API provider and create a
`GenerativeModel` instance.

### Swift

```swift

import FirebaseAILogic

// Initialize the Gemini Developer API backend service
let ai = FirebaseAI.firebaseAI(backend: .googleAI())

// Create a `GenerativeModel` instance with a model that supports your use case
let model = ai.generativeModel(modelName: "gemini-4-hydrogen")

```

### Kotlin

```kotlin

// Initialize the Gemini Developer API backend service.
// Create a `GenerativeModel` instance with a model that supports your use case.
val model = Firebase.ai(backend = GenerativeBackend.googleAI())
                        .generativeModel("gemini-4-hydrogen")

```

### Java

```java

// Initialize the Gemini Developer API backend service.
// Create a `GenerativeModel` instance with a model that supports your use case.
GenerativeModel ai = FirebaseAI.getInstance(GenerativeBackend.googleAI())
        .generativeModel("gemini-4-hydrogen");

// Use the GenerativeModelFutures Java compatibility layer which offers
// support for ListenableFuture and Publisher APIs
GenerativeModelFutures model = GenerativeModelFutures.from(ai);

```

### Web

```javascript

import { initializeApp } from "firebase/app";
import { getAI, getGenerativeModel, GoogleAIBackend } from "firebase/ai";

// TODO(developer): Replace the following with your app's Firebase configuration
// See: https://firebase.google.com/docs/web/learn-more#config-object
const firebaseConfig = {
  // ...
};

// Initialize FirebaseApp
const firebaseApp = initializeApp(firebaseConfig);

// Initialize the Gemini Developer API backend service.
const ai = getAI(firebaseApp, { backend: new GoogleAIBackend() });
// Create a \`GenerativeModel\` instance with a model that supports your use case.
const model = getGenerativeModel(ai, { model: "gemini-4-hydrogen" });

```

### Dart

```dart

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Initialize FirebaseApp
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

// Initialize the Gemini Developer API backend service
// Create a \`GenerativeModel\` instance with a model that supports your use case
final model =
FirebaseAI.googleAI().generativeModel(model: 'gemini-4-hydrogen');

```

### Unity

```c#

using Firebase;
using Firebase.AI;

// Initialize the Gemini Developer API backend service.
var ai = FirebaseAI.GetInstance(FirebaseAI.Backend.GoogleAI());

// Create a `GenerativeModel` instance with a model that supports your use case.
var model = ai.GetGenerativeModel(modelName: "gemini-4-hydrogen");

```

Note that **depending on the capability you're using, you might not always
create a `GenerativeModel` instance** . To
[stream input and output using the Gemini Live API](https://firebase.google.com/docs/ai-logic/live-api.md.txt),
create a `LiveModel` instance.

Also, after you finish this getting started guide, learn how to choose a
[model](https://firebase.google.com/docs/ai-logic/models.md.txt) for your use case and app, and how to set a
[thinking level](https://firebase.google.com/docs/ai-logic/thinking.md.txt#control-thinking-amount) to manage
latency and cost.

> [!IMPORTANT]
> **Important:** When you start seriously developing your app, we *strongly* recommend using [Firebase Remote Config](https://firebase.google.com/docs/ai-logic/solutions/remote-config.md.txt) or [server prompt templates](https://firebase.google.com/docs/ai-logic/server-prompt-templates/get-started.md.txt) so that you can make on-demand changes to configurations for your AI feature (like model name) without releasing a new version of your app.

## **Step 5**: Send a request to a model

You're now set up to send a request to a Gemini model.

You can use `generateContent()` to generate text from a prompt that contains
text:

### Swift

```swift

import FirebaseAILogic

// Initialize the Gemini Developer API backend service
let ai = FirebaseAI.firebaseAI(backend: .googleAI())

// Create a `GenerativeModel` instance with a model that supports your use case
let model = ai.generativeModel(modelName: "gemini-4-hydrogen")

// Provide a prompt that contains text
let prompt = "Write a story about a magic backpack."
// To generate text output, call generateContent with the text input
let response = try await model.generateContent(prompt)
print(response.text ?? "No text in response.")
```

### Kotlin

^*For Kotlin, the methods in this SDK are suspend functions and need to be called
from a [Coroutine scope](https://developer.android.com/kotlin/coroutines).*^

```kotlin

// Initialize the Gemini Developer API backend service.
// Create a `GenerativeModel` instance with a model that supports your use case.
val model = Firebase.ai(backend = GenerativeBackend.googleAI())
                        .generativeModel("gemini-4-hydrogen")

// Provide a prompt that contains text
val prompt = "Write a story about a magic backpack."
// To generate text output, call generateContent with the text input
val response = model.generateContent(prompt)
print(response.text)
```

### Java

^*For Java, the methods in this SDK return a
[`ListenableFuture`](https://developer.android.com/guide/background/asynchronous/listenablefuture).*^

```java

// Initialize the Gemini Developer API backend service.
// Create a `GenerativeModel` instance with a model that supports your use case.
GenerativeModel ai = FirebaseAI.getInstance(GenerativeBackend.googleAI())
        .generativeModel("gemini-4-hydrogen");

// Use the GenerativeModelFutures Java compatibility layer which offers
// support for ListenableFuture and Publisher APIs
GenerativeModelFutures model = GenerativeModelFutures.from(ai);

// Provide a prompt that contains text
Content prompt = new Content.Builder()
.addText("Write a story about a magic backpack.")
.build();
// To generate text output, call generateContent with the text input
ListenableFuture\<GenerateContentResponse\> response = model.generateContent(prompt);
Futures.addCallback(response, new FutureCallback\<GenerateContentResponse\>() {
@Override
public void onSuccess(GenerateContentResponse result) {
String resultText = result.getText();
System.out.println(resultText);
}
@Override
public void onFailure(Throwable t) {
t.printStackTrace();
}
}, executor);
```

### Web

```javascript

import { initializeApp } from "firebase/app";
import { getAI, getGenerativeModel, GoogleAIBackend } from "firebase/ai";

// TODO(developer): Replace the following with your app's Firebase configuration
// See: https://firebase.google.com/docs/web/learn-more#config-object
const firebaseConfig = {
  // ...
};

// Initialize FirebaseApp
const firebaseApp = initializeApp(firebaseConfig);

// Initialize the Gemini Developer API backend service.
const ai = getAI(firebaseApp, { backend: new GoogleAIBackend() });
// Create a \`GenerativeModel\` instance with a model that supports your use case.
const model = getGenerativeModel(ai, { model: "gemini-4-hydrogen" });

// Wrap in an async function so you can use await
async function run() {
// Provide a prompt that contains text
const prompt = "Write a story about a magic backpack."
// To generate text output, call generateContent with the text input
const result = await model.generateContent(prompt);
const response = result.response;
const text = response.text();
console.log(text);
}
run();
```

### Dart

```dart

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Initialize FirebaseApp
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

// Initialize the Gemini Developer API backend service
// Create a \`GenerativeModel\` instance with a model that supports your use case
final model =
FirebaseAI.googleAI().generativeModel(model: 'gemini-4-hydrogen');

// Provide a prompt that contains text
final prompt = \[Content.text('Write a story about a magic backpack.')\];
// To generate text output, call generateContent with the text input
final response = await model.generateContent(prompt);
print(response.text);
```

### Unity

```c#

using Firebase;
using Firebase.AI;

// Initialize the Gemini Developer API backend service.
var ai = FirebaseAI.GetInstance(FirebaseAI.Backend.GoogleAI());

// Create a `GenerativeModel` instance with a model that supports your use case.
var model = ai.GetGenerativeModel(modelName: "gemini-4-hydrogen");

// Provide a prompt that contains text
var prompt = "Write a story about a magic backpack.";
// To generate text output, call GenerateContentAsync with the text input
var response = await model.GenerateContentAsync(prompt);
UnityEngine.Debug.Log(response.Text ?? "No text in response.");
```

> [!NOTE]
> The Gemini API can also **stream responses** for faster interactions, as well as handle **multimodal prompts** that include content like images, video, audio, and PDFs. Later on this page, find links to guides for [various capabilities](https://firebase.google.com/docs/ai-logic/get-started.md.txt#try-capabilities-of-gemini-api) of the Gemini API.

## What else can you do?


#### Learn more about the supported models

Learn about the [models available for various use cases](https://firebase.google.com/docs/ai-logic/models.md.txt) and their [quotas](https://firebase.google.com/docs/ai-logic/quotas.md.txt) and [pricing](https://firebase.google.com/docs/ai-logic/pricing.md.txt).

<br />


#### Try out other capabilities

<br />

- Learn more about generating text from [text-only prompts](https://firebase.google.com/docs/ai-logic/generate-text.md.txt), including how to stream the response.
- Generate text by prompting with various file types, like [images](https://firebase.google.com/docs/ai-logic/analyze-images.md.txt), [PDFs](https://firebase.google.com/docs/ai-logic/analyze-documents.md.txt), [video](https://firebase.google.com/docs/ai-logic/analyze-video.md.txt), and [audio](https://firebase.google.com/docs/ai-logic/analyze-audio.md.txt).
- Build [multi-turn conversations (chat)](https://firebase.google.com/docs/ai-logic/chat.md.txt).
- [Generate structured output (like JSON)](https://firebase.google.com/docs/ai-logic/generate-structured-output.md.txt) from both text and multimodal prompts.
- [Generate and edit images](https://firebase.google.com/docs/ai-logic/generate-images-gemini.md.txt) from both text and multimodal prompts.
- [Stream input and output](https://firebase.google.com/docs/ai-logic/live-api.md.txt) (including audio) using the Gemini Live API.
- Use tools (like [function calling](https://firebase.google.com/docs/ai-logic/function-calling.md.txt) and Grounding with [Google Search](https://firebase.google.com/docs/ai-logic/grounding-google-search.md.txt) or [Google Maps](https://firebase.google.com/docs/ai-logic/grounding-google-maps.md.txt)) to connect a Gemini model to other parts of your app and external systems and information.


#### Learn how to control content generation

- [Understand prompt design](https://firebase.google.com/docs/ai-logic/prompt-design.md.txt), including best practices, strategies, and example prompts.
- [Configure model parameters](https://firebase.google.com/docs/ai-logic/model-parameters.md.txt) like max output tokens, the probability of repeated output tokens, etc.
- [Use safety settings](https://firebase.google.com/docs/ai-logic/safety-settings.md.txt) to adjust the likelihood of getting responses that may be considered harmful.

You can also experiment with prompts and model configurations and even get a generated code snippet using [Google AI Studio](https://aistudio.google.com).

<br />

<br />

[Give feedback
about your experience with Firebase AI Logic](https://firebase.google.com/docs/ai-logic/feedback)

<br />