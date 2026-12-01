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
- Record each expense as it happens (amount, category, date, comment) and see what is left of every limit
- Leftovers move to the linked savings automatically when the period ends
- Financial history with every expense of the period (CSV export)
- Sync data across devices when signed in
- Interactive tutorial: highlights the real buttons and walks the user through currency → period → income → savings → categories → first expense
- 50 currencies with search; 36 category colors plus any custom color
- In-app Help section explaining the budget logic
- Material 3 Expressive design: tonal colours, Roboto Flex, wavy progress indicators, expressive shapes and spring animations; light and dark themes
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
- **Google sign-in** stores data in Firestore under `users/{uid}` and syncs it across devices. Demo data is not moved to the account.

The same explanation is available inside the app: *Settings → Help → How the app works*.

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
- The Roboto Flex font is bundled under the SIL Open Font License (`assets/fonts/RobotoFlex-OFL.txt`).
- Demo mode stores data locally instead of syncing to Firestore.
