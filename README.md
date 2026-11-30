# Budget App

Budget App is a personal finance tracker built with Flutter and Firebase. It helps you keep track of expenses, accumulation goals, and financial entries in one place.

## Live Demo

Web version: https://budget-app-flutter-1678f.web.app

Android, Windows and macOS builds are attached to every [GitHub Release](../../releases/latest):

- **Android** — `budget-app-android.apk`
- **Windows** — `budget-app-windows-setup.exe` (installs for the current user, no admin rights needed).
  The installer is not code-signed, so SmartScreen may warn: *More info → Run anyway*.
- **macOS** — `budget-app-macos.dmg`: drag *Budget Tracker* to *Applications*.
  The app is not notarized: on first launch right-click it → *Open*, or allow it in
  *System Settings → Privacy & Security*.

## What It Does

- Google sign-in
- Anonymous demo mode
- Store data in Firebase Firestore per user
- Manage expense categories
- Manage accumulation categories
- Budget periods: week, 2 weeks, month (from any start day, e.g. payday) or a custom number of days
- Income per period: see how much is allocated to category limits; the unallocated part goes to a chosen savings
- Track spending per period and financial history (CSV export)
- Sync data across devices when signed in

## Tech Stack

- Flutter
- Firebase Authentication
- Cloud Firestore
- Google Sign-In
- Bloc for state management
- GetIt for dependency injection
- GoRouter for navigation

## Project Structure

- `lib/` - application code
- `android/` - Android configuration
- `ios/` - iOS configuration
- `web/` - web entry point and assets
- `.github/workflows/` - GitHub Actions deployment workflow

## CI / Releases

GitHub Actions on every push to `master`:

- `firebase-hosting.yml` deploys the web version and `firestore.rules` to Firebase
- `build-apps.yml` builds Android (APK), Windows and macOS and publishes them as a GitHub Release

Repository secrets used by the builds:

| Secret | Purpose |
|---|---|
| `FIREBASE_TOKEN` | Firebase Hosting / rules deploy |
| `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD` | Release signing key for the APK (its SHA-1 must be added in Firebase) |
| `DESKTOP_GOOGLE_CLIENT_ID`, `DESKTOP_GOOGLE_CLIENT_SECRET` | OAuth client of type "Desktop app" for Google sign-in on Windows/macOS |

## Local Setup

1. Install Flutter.
2. Run:

```bash
flutter pub get
flutter run
```

3. For web:

```bash
flutter run -d chrome
```

4. For Windows/macOS with Google sign-in, pass the desktop OAuth client:

```bash
flutter run -d windows --dart-define=DESKTOP_GOOGLE_CLIENT_ID=... --dart-define=DESKTOP_GOOGLE_CLIENT_SECRET=...
```

## Firebase

This app uses Firebase for authentication and cloud storage. Make sure your Firebase project is configured with:

- Firebase Authentication enabled
- Google sign-in enabled
- Cloud Firestore enabled
- Correct Android SHA-1 and web OAuth client configuration

## Notes

- Web sign-in uses a Firebase popup flow.
- Android sign-in uses Google Sign-In with Firebase Auth.
- Windows and macOS sign in through the system browser (OAuth loopback flow with PKCE).
- The Manrope font is bundled under the SIL Open Font License (`assets/fonts/Manrope-OFL.txt`).
- Demo mode stores data locally instead of syncing to Firestore.
