# Avanti

Avanti is a workout journal built for the Professional Training in Mobile Applications course. It uses Flutter, Dart, Firebase Authentication, and Cloud Firestore. The Android project also has a local browser build for phone-width testing.

## Features

- Email and password registration, sign-in, email verification, and logout.
- A Home dashboard with actual Monday-to-Sunday workout totals and recent activity.
- Manual workout logging, a live Activity history, workout-type filtering, details, editing, and confirmed deletion.
- A Profile with initials, email verification status, all-time totals, and name editing.

Running, Walking, and Cycling accept an optional distance. The other activities use duration, date, and optional notes.

## Project structure

| Path | Role |
| --- | --- |
| `lib/main.dart`, `lib/firebase_options.dart` | Initialize Firebase with the generated Web and Android client configuration. |
| `lib/auth_gate.dart` | Choose sign-in, verification, or the main app from the Firebase session. |
| `lib/screens/` | Authentication forms, the three main tabs, and workout forms and details. |
| `lib/models/workout.dart` | Workout fields, weekly and all-time totals, and display formatting. |
| `lib/services/` | Small classes for Authentication and Firestore operations. |
| `lib/theme/`, `lib/widgets/` | Shared Material styling and UI elements. |
| `android/`, `web/`, `test/` | Android and browser build files and Flutter tests. |
| `firebase.json`, `firestore.rules` | Firebase CLI rules target and database permissions. |

## Set up Firebase

After cloning, generate the local Firebase configuration with FlutterFire before building, running, or testing Avanti. Use a Firebase project you own or have permission to access.

The project requires Flutter 3.50 with Dart 3.14. It uses the official `material_ui` package supplied by Flutter's current Android project template. The app targets Java and Kotlin bytecode 17 and supports Android API 24 and later. Install an Android SDK and use `flutter doctor -v` to check your setup. [Flutter Android setup](https://docs.flutter.dev/platform-integration/android/setup), [Flutter Material package](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)

1. Sign into the Firebase Console and select your existing Avanti project, or create a new project. Open **Authentication**, click **Get started** if prompted, then enable **Email/Password** under **Sign-in method**. If the project has no Cloud Firestore database, create the default database in production mode. [Authentication setup](https://firebase.google.com/docs/auth/flutter/start), [Firestore setup](https://firebase.google.com/docs/firestore/quickstart)
2. In **Project settings → Your apps**, register an Android app with package name `com.aastmt.avanti`. You can also let FlutterFire CLI register this app in the next step. [Firebase Android setup](https://firebase.google.com/docs/android/setup)
3. Install Node.js and run the commands below from the Avanti project folder. `firebase login` opens a Google consent page and requires an account with access to the Firebase project. In FlutterFire, select that project. If `flutterfire` is unavailable after installation, add the Dart Pub cache `bin` directory printed by Dart to your PATH and reopen the terminal. [Firebase CLI setup](https://firebase.google.com/docs/cli), [FlutterFire setup](https://firebase.google.com/docs/flutter/setup)

   ```powershell
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   firebase login
   flutterfire configure --platforms=android,web
   ```

4. FlutterFire generates `lib/firebase_options.dart` for `DefaultFirebaseOptions.currentPlatform` and `android/app/google-services.json` for Android. Keep both files paired with the same Firebase project. If FlutterFire adds project-specific `flutter` metadata to `firebase.json`, keep the `firestore` rules entry when preparing changes for Git.
5. Deploy the supplied rules using your own Firebase project ID. The signed-in account needs permission to deploy rules. If FlutterFire updated `firebase.json`, confirm it still contains `"firestore": {"rules": "firestore.rules"}`. [Deploy Firebase rules](https://firebase.google.com/docs/rules/manage-deploy)

   ```powershell
   firebase deploy --only firestore:rules --project YOUR_FIREBASE_PROJECT_ID
   ```

### Manual Android setup

For Android-only manual setup, import `firebase_setup.dart` in `lib/main.dart` to use the native Android resources. Download `google-services.json` for the registered Android app from Firebase **Project settings**, then place it in `android/app/`. This project's Android build applies the Google Services plugin when that file is present. If you need the debug SHA-1 described in the lecture, run `.\gradlew.bat signingReport` from `android/` and add the fingerprint in Firebase Console. The Email/Password provider does not require a SHA-1 for this flow. Deploy the rules using step 5. [Firebase Android setup](https://firebase.google.com/docs/android/setup), [Firebase Authentication setup](https://firebase.google.com/docs/auth/flutter/start)

### Build and run

To run in a browser, use the following commands from the app folder.

```powershell
flutter pub get
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8080
```

Open `http://127.0.0.1:8080` in Chrome. Press **F12**, then **Ctrl+Shift+M** in DevTools and select a phone size. This runs the browser build at a phone viewport. [Chrome Device Mode](https://developer.chrome.com/docs/devtools/device-mode)

### Android build

Start an Android emulator or connect a phone with USB debugging enabled. Run these commands from the app folder and replace `ANDROID_DEVICE_ID` with the ID listed by Flutter.

```powershell
flutter pub get
flutter devices
flutter run -d ANDROID_DEVICE_ID
flutter build apk --debug
```

## Database

| Path | Fields |
| --- | --- |
| `users/{uid}` | `name` (String), `email` (String), `createdAt` (Timestamp). The document ID is the Firebase Authentication UID. |
| `workouts/{workoutId}` | `userId` (String), `type` (String), `durationMinutes` (int), `distanceKm` (double or null), `date` (Timestamp), `notes` (String), `createdAt` (Timestamp). |

The rules permit a user to create and read their own profile during registration. Name changes require a verified account. Workout access requires a verified account and a matching owner UID. The rules keep workout ownership and creation timestamps immutable.

## Course references

The attached lectures serve as technical references. Their example projects and exercises are separate from Avanti's assignment requirements.

| Lecture | Where it appears in Avanti |
| --- | --- |
| Week-1_Introduction to Flutter | Android Flutter scaffold, `lib/main.dart`, widget trees, and Firebase as a backend. |
| Dart Basics | Typed controller values, functions, `final` and `const`, operators, and string interpolation. |
| Dart Fundamentals | `Workout` constructors, nullable distance, lists used for filters, maps for documents, and loops for totals. |
| Flutter Widgets | Stateful forms and stateless display widgets with `Row`, `Column`, `Container`, `Padding`, and `SizedBox`. |
| Layout & Navigation | `ListView.builder` with `ListTile` in Activity and `Navigator.push()` and `Navigator.pop()` for secondary screens. |
| State Management Basics (1) | `setState()` for tabs, filters, loading, and password visibility. Form keys, validation, and controller disposal. |
| Theming & UI Enhancement | `ThemeData`, `TextTheme`, Material icons, and shared colors and spacing in `app_theme.dart`. |
| Firebase Setup & Flutter Authentication | FlutterFire and manual Android setup, Java 17 and API 24, email/password authentication, verification, and the reactive session gate. |

## Project discussion

- `_createAccount()` creates the Auth user, writes their profile with `set()`, and sends the verification email. If a later step fails, retrying continues with the unfinished step.
- `AuthGate` listens to `authStateChanges()`. `refreshVerification()` calls `reload()`, reads the updated `emailVerified`, and refreshes the ID token before opening the app.
- `watchWorkouts()` uses `where()` and `snapshots()` to supply the signed-in user's records to a `StreamBuilder`. History filters locally and `WorkoutTotals.fromWorkouts()` loops through the records to calculate the dashboard totals.
- `_saveWorkout()` validates the form and calls Firestore `add()` or `update()`. The history and summaries refresh through the same stream. The details screen confirms before calling `delete()`.

## Verification

Run `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, and `flutter test` from the app folder. The tests cover weekly totals, the setup screen, sign-in validation, history filtering, workout validation with a simulated keyboard, and the deletion confirmation. Local Firestore emulator checks passed for owner CRUD, verification requirements, profile access, and cross-account isolation.

The browser workflow passed at a phone-size viewport against local Firebase Auth and Firestore emulators. It covered registration, the email verification gate, workout creation and live totals, history filtering and details, workout editing and deletion, profile editing, sign-in and logout, and isolation between two accounts.

The cloud-connected browser build passed the same workout, profile, sign-in, and isolation checks with temporary Firebase accounts. The live test applied Firebase-generated verification links and confirmed the app refreshed access after verification. Both accounts and their test data were removed afterward. Verification email delivery to a real inbox can be checked when registering through the app.

The original Android debug build was attempted. Flutter reported a missing Android SDK, and there was no Android emulator or device available in this workspace. The browser build can be tested with two verified accounts to check registration, email delivery and verification, login and logout, workout creation, editing, deletion and filtering, name changes, and data isolation.
