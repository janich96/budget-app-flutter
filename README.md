# Budget Tracker

Budget Tracker is a personal finance tracker built with Flutter and Firebase. It helps you keep track of expenses, accumulation goals, and financial entries in one place.

## Live Demo

Web version: https://budget-app-flutter-1678f.web.app

Builds for every platform are attached to every [GitHub Release](../../releases/latest):

- **Android** — `budget-app-android.apk`
- **Wear OS** — `budget-app-wear-os.apk`: a companion for the watch, see [Watch apps](#watch-apps).
- **iPhone + Apple Watch** — `budget-app-ios-unsigned.ipa`. The build is not signed (no paid Apple Developer
  account): sign and install it with [AltStore](https://altstore.io) or [Sideloadly](https://sideloadly.io)
  using your Apple ID. With a free Apple ID the app has to be re-signed every 7 days.
- **Windows** — `budget-app-windows-setup.exe` (installs for the current user, no admin rights needed).
  The installer is not code-signed, so SmartScreen may warn: *More info → Run anyway*.
- **macOS** — `budget-app-macos.dmg`: drag *Budget Tracker* to *Applications*.
  The app is not notarized: on first launch right-click it → *Open*, or allow it in
  *System Settings → Privacy & Security*.
- **Linux** — `budget-app-linux-x64.flatpak`: open it in GNOME Software / KDE Discover, or run
  `flatpak install --user budget-app-linux-x64.flatpak`. Flatpak downloads the GNOME runtime from
  [Flathub](https://flathub.org/setup) on first install. Remove with `flatpak uninstall com.antigravity.budget.budget_app`.

### Updates

Builds from GitHub Releases update themselves: on launch (at most every 12 hours) and in
*Settings → About → Check for updates* the app looks at the latest release and offers the new version.

| Platform | How the update is installed |
| --- | --- |
| Android | The APK is downloaded and opened in the system installer. The first time Android asks to allow installing apps from Budget Tracker. |
| Windows | The installer runs silently and starts the app again. |
| macOS | The app replaces itself in *Applications* and restarts. If it cannot (no write access, started from the disk image or *Downloads*), it opens the new disk image instead. |
| Linux | The `.flatpak` is downloaded and opened in GNOME Software / KDE Discover: click *Install*. |
| iPhone | The app only tells about the new version and opens the release page: unsigned builds have to be re-signed with AltStore or Sideloadly. |
| Wear OS | Not updated in-app: install the new `budget-app-wear-os.apk` with `adb`. |

Every download is checked against the SHA-256 that GitHub publishes for the release file. Only CI builds
check for updates (they get `--dart-define=UPDATE_REPO=… --dart-define=RELEASE_BUILD=…`); local builds do not.
Android updates install only over an APK signed with the same key, so the `ANDROID_KEYSTORE_*` secrets must stay the same.

When the app was installed from a store that updates it, the app stays silent about new versions, even if it is
the same build as on GitHub:

| Platform | Treated as a store install |
| --- | --- |
| Android | Installed by Google Play, RuStore, Galaxy Store, AppGallery, Xiaomi GetApps, OPPO/vivo stores, Amazon Appstore, F-Droid clients or Obtainium (`androidStoreInstallers` in `lib/features/update/domain/app_update.dart`). An APK opened by hand or installed with `adb` is not. |
| iPhone | Has an App Store or TestFlight receipt; AltStore and Sideloadly installs do not. |
| macOS | Has a Mac App Store receipt (`Contents/_MASReceipt`). |
| Windows | Runs from a Microsoft Store package (`WindowsApps`). |
| Linux | Runs as a Snap. Flathub builds the app itself without the update flags, so they never check. |

Builds released before 3.2.0 have no updater: install 3.2.0 once by hand. 3.2.0 also drops the macOS App Sandbox
(required only in the App Store) so the app can replace itself; settings are moved over on first launch, signing in
again may be needed once.

## What It Does

- Sign-in with Google or with email and password (with password reset)
- Anonymous demo mode
- Store data in Firebase Firestore per user
- Manage expense categories
- Manage accumulation categories
- Budget periods: week, 2 weeks, month (from any start day, e.g. payday) or a custom number of days
- Income per period: see how much is allocated to category limits; the unallocated part goes to a chosen savings
- Record each expense as it happens (amount, category, date, comment) and see what is left of every limit
- Leftovers move to the linked savings automatically when the period ends
- Financial history with every expense of the period (CSV export)
- Sync data across devices when signed in
- Interactive tutorial: highlights the real buttons and walks the user through currency → period → income → savings → categories → first expense
- 50 currencies with search; 36 category colors plus any custom color
- In-app Help section explaining the budget logic
- Material 3 Expressive design: tonal colours, Roboto Flex, wavy progress indicators, expressive shapes and spring animations; light and dark themes
- Watch companions for Wear OS and Apple Watch: what is left of the period and of every category, savings,
  and quick expense entry from the wrist; on Wear OS also a tile and a watch face complication
- Home screen shortcuts: *New expense* and *History* from a long press on the app icon (Android, iPhone),
  and an Android home screen widget with what is left to spend and a button to record an expense
- In-app updates for builds downloaded from GitHub Releases (see [Updates](#updates))
- Adapts to each platform: Liquid Glass–style tab bar and iOS page transitions on iPhone, translucent sidebar on macOS, Mica window and WinUI-style navigation on Windows 11, system fonts in the desktop apps

## How It Works

The app is built around one idea: **plan limits per category, record purchases as they happen,
and when the period ends let every leftover flow into savings automatically.**

### Core concepts

| Concept | Meaning |
| --- | --- |
| **Budget period** | How often you plan: a week (any start weekday), 2 weeks, a month (any start day 1–28, e.g. payday) or N days. Set in *Settings → Budget*. |
| **Spending category** | What you spend on (“Groceries”, “Transport”). Has a **limit per period** and a color. A limit is a plan, not a ban. |
| **Savings** | A goal or reserve (“Emergency fund”, “Vacation”) with a starting balance and an optional target amount. |
| **Link** | A category can be linked to savings: its leftover tops the savings up, its overspending is taken from them. |
| **Income per period** | Optional. Shows how much income is allocated to limits and how much is free. |
| **Unallocated income** | Income minus the sum of limits. Goes to the savings chosen in *Settings → Budget*. If limits exceed income, the app warns (it never blocks) and the difference is taken from those savings. |
| **Expense** | One purchase: amount, category, date and an optional comment. It belongs to the period its date falls into. |
| **Entry** | One per period: the expenses of the period, the total per category and the snapshot of limits, links and income. Created by the first expense of the period; totals can also be entered at once (*Period totals*). |
| **Settlement** | The day after a period ends, its leftovers and overspending go to the linked savings. While it runs, savings show the amount expected at the period end. |

### Typical flow

1. Choose the budget period (and, optionally, your income per period).
2. Create savings, then spending categories with limits; link categories to savings.
3. Whenever you buy something, tap **+**, enter the amount and pick the category. The form shows what is left of every limit.
4. Watch the dashboard: progress per category, money left to spend, savings balances and what they will receive at the period end.
5. When the period ends, leftovers move to the savings and a new period starts with fresh limits.

### How balances are calculated

```text
savings balance = starting balance
                + manual top-ups / withdrawals
                + Σ (limit − spent) of categories linked to these savings
                + Σ (income − Σ limits) of periods where these savings receive unallocated income

total balance   = Σ savings balances − overspending that has no savings to come from
```

Only **finished** periods are counted: a period is settled the day after its last day.
For the running period the dashboard shows the expected amount per savings instead.

Leftovers of categories that are **not linked** to savings go nowhere; their overspending reduces the total balance.
When every category is linked and income is set, the total change equals *earned − spent*.

**Example** (monthly, income 90,000):

| Category | Limit | Linked to | Spent | Effect |
| --- | ---: | --- | ---: | --- |
| Groceries | 25,000 | Emergency fund | 21,400 | +3,600 → Emergency fund |
| Eating out | 10,000 | Vacation | 12,300 | −2,300 → Vacation |
| Home | 35,000 | — | 35,000 | 0 |
| *Unallocated* | 90,000 − 70,000 | Emergency fund | | +20,000 → Emergency fund |

Result: Emergency fund +23,600, Vacation −2,300, total +21,300 = 90,000 earned − 68,700 spent.

### Changes never rewrite the past

Each entry stores a snapshot of the limits, links and income. While the period runs, the snapshot follows the settings;
once it has ended, it is frozen. Changing a limit, a link or your income later affects only the current and future periods;
past periods and savings balances stay the same.
Changing the period length offers to rescale limits and income proportionally (e.g. weekly 1,000 → monthly ≈ 4,348).

### Demo mode vs. account

- **Demo mode** keeps data on the device only (SharedPreferences).
- **Signing in** (Google or email and password) stores data in Firestore under `users/{uid}` and syncs it across devices.
  Demo data is not moved to the account. Google and email are separate accounts unless they share the address:
  an account created with Google can also get a password through *Forgot password?*.

The same explanation is available inside the app: *Settings → Help → How the app works*.

## Watch apps

The watch apps are companions of the phone app: they show the current period and let you record an expense
in two taps, while categories, limits, settings and history stay on the phone.

- **Home screen**: what is left to spend in the period (with a progress ring on round Wear OS screens),
  every category with its remaining limit, savings balances and what they will receive at the period end.
- **Recording an expense**: *Expense* → amount → category, or tap a category → amount. The amount is counted
  right away; the watch shows how many expenses are still waiting for the phone.
- **Language and currency** follow the phone app.
- **Wear OS tile** (*Budget*): what is left with the spending ring and an *Expense* button that opens the keypad.
- **Wear OS complication** (*Left to spend*) for watch faces: short text, a range that shrinks as you spend,
  or long text. The tile and the complication update in the background whenever the phone sends new data.

The watch has no sign-in of its own: the phone sends it a ready-made summary and records the expenses
it receives, in the account or in demo mode — whichever is open on the phone.

| | Wear OS | Apple Watch |
| --- | --- | --- |
| Code | Flutter: `lib/main_wear.dart`, `lib/wear/` | SwiftUI: `ios/BudgetWatch` |
| Phone ↔ watch | Wearable Data Layer (`android/app/src/{phone,wear}`) | WatchConnectivity (`ios/Runner/WatchBridge.swift`) |
| Requirements | Wear OS 3+, paired with an Android phone | watchOS 10+, paired with an iPhone |

Expenses recorded on the watch are queued by the system and delivered even if the phone is away for a while.
The phone saves them as soon as the app is opened (immediately if it is already open); until then they show as
*waiting for phone*. Both sides use the same JSON format (`lib/features/watch/watch_snapshot.dart`).

**Installing on Wear OS.** The watch APK must be signed with the same key as the phone APK (the release builds are).
Enable *Developer options → ADB debugging* and *Debug over Wi-Fi* on the watch, then:

```bash
adb connect <watch-ip>:5555
adb install budget-app-wear-os.apk
```

**Installing on Apple Watch.** The watch app is embedded in the iPhone app (`Runner.app/Watch`) and is installed
from the *Watch* app on the iPhone (*Available apps*). Sideloading tools do not always carry the embedded watch app over;
the reliable way is to build from Xcode on a Mac: open `ios/Runner.xcworkspace`, choose your team for the *Runner*
and *BudgetWatch* targets, and run *Runner* on the iPhone.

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
- `lib/main_wear.dart`, `lib/wear/` - Wear OS app
- `lib/features/watch/` - data exchange between the phone and the watch
- `lib/features/update/` - in-app updates from GitHub Releases
- `lib/core/cloud/` - Firestore REST client (Linux)
- `android/` - Android configuration; `app/src/phone` and `app/src/wear` are the two flavors
- `ios/` - iOS configuration; `BudgetWatch/` is the Apple Watch app
- `linux/` - Linux runner; `packaging/` holds the Flatpak manifest, the menu entry and the AppStream metadata
- `web/` - web entry point and assets
- `.github/workflows/` - GitHub Actions deployment workflow

## CI / Releases

GitHub Actions on every push to `master`:

- `firebase-hosting.yml` deploys the web version and `firestore.rules` to Firebase
- `build-apps.yml` builds Android and Wear OS (APK), iOS with the Apple Watch app (unsigned IPA), Windows, macOS
  and Linux (Flatpak) and publishes them as a GitHub Release

Repository secrets used by the builds:

| Secret | Purpose |
|---|---|
| `FIREBASE_TOKEN` | Firebase Hosting / rules deploy |
| `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD` | Release signing key for the APK (its SHA-1 must be added in Firebase) |
| `DESKTOP_GOOGLE_CLIENT_ID`, `DESKTOP_GOOGLE_CLIENT_SECRET` | OAuth client of type "Desktop app" for Google sign-in on Windows/macOS/Linux |
| `IOS_GOOGLE_CLIENT_ID` | OAuth client of type "iOS" (bundle ID `com.antigravity.budget.budgetApp`) for Google sign-in on iPhone. Optional: without it the iPhone app works in demo mode only |

## Local Setup

1. Install Flutter.
2. Run:

```bash
flutter pub get
flutter run                     # desktop, web, iOS
flutter run --flavor phone      # Android phone
flutter run --flavor wear -t lib/main_wear.dart   # Wear OS watch or emulator
```

Android has two flavors (`phone` and `wear`), so Android builds need `--flavor`:
`flutter build apk --flavor phone`, `flutter build apk --flavor wear -t lib/main_wear.dart`.

3. For web:

```bash
flutter run -d chrome
```

4. For Windows/macOS/Linux with Google sign-in, pass the desktop OAuth client:

```bash
flutter run -d windows --dart-define=DESKTOP_GOOGLE_CLIENT_ID=... --dart-define=DESKTOP_GOOGLE_CLIENT_SECRET=...
```

5. To build the Linux Flatpak locally (needs `flatpak` and `flatpak-builder`):

```bash
flutter build linux --release
flatpak-builder --user --install-deps-from=flathub --force-clean \
  --repo=build/flatpak-repo build/flatpak linux/packaging/com.antigravity.budget.budget_app.yml
flatpak build-bundle --runtime-repo=https://dl.flathub.org/repo/flathub.flatpakrepo \
  build/flatpak-repo budget-app-linux-x64.flatpak com.antigravity.budget.budget_app
```

## Firebase

This app uses Firebase for authentication and cloud storage. Make sure your Firebase project is configured with:

- Firebase Authentication enabled
- Google sign-in enabled
- Email/Password sign-in enabled (*Authentication → Sign-in method → Email/Password*); otherwise the app answers
  “Email sign-in is not available yet”
- Cloud Firestore enabled
- Correct Android SHA-1 and web OAuth client configuration

## Notes

- Web sign-in uses a Firebase popup flow.
- Android sign-in uses Google Sign-In with Firebase Auth.
- Windows, macOS and Linux sign in with Google through the system browser (OAuth loopback flow with PKCE).
- Email sign-in uses Firebase Authentication everywhere (the Identity Toolkit REST API on Linux).
- FlutterFire has no Linux support, so on Linux the app talks to Firebase through its REST APIs
  (Identity Toolkit for sign-in, Firestore REST for data, `lib/core/cloud`). Data and security rules are the same;
  changes made on other devices appear within a minute instead of instantly. The app polls Firestore once a minute
  while its window is focused, right away when the window gets focus again and after its own changes; while the
  window is minimized or unfocused it does not poll at all. Each poll reads all of the user's documents, and the free
  Spark plan allows 50,000 reads a day for the whole project.
- The Roboto Flex font is bundled under the SIL Open Font License (`assets/fonts/RobotoFlex-OFL.txt`).
- Demo mode stores data locally instead of syncing to Firestore.
