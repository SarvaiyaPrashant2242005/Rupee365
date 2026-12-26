<p align="center">
  <img src="assets/icons/rupee365_logo.png" alt="Rupee365 Logo" width="96" />
</p>

<h1 align="center">Rupee365</h1>

<p align="center">
  <strong>Save a little. Achieve a lot.</strong><br/>
  A flexible, 100% offline savings challenge tracker built with Flutter.
</p>

> **Note:** Rupee365 is strictly a personal savings **tracking** application. It does not connect to bank accounts, transfer, hold, or invest actual money.

---

## Overview

Rupee365 lets you create savings challenges of any length (`1` to `N` entries). For a challenge of length `N`, numbers `1..N` are generated and the total target is calculated automatically:

```text
Target = N × (N + 1) / 2
```

For a **365-day challenge**, the target is `365 × 366 / 2 = ₹66,795`.

Unlike rigid daily challenges, Rupee365 is completely flexible:
- Select **any available number in any order** (no sequential lock).
- Save **multiple numbers on the same day**.
- Miss days freely with **no penalties or failed challenges**.
- A challenge officially starts on the date of your **first saved entry**, not when it is created.

---

## Features

- **Flexible Challenge Creation**
  - Presets: `30`, `50`, `100`, `180`, `365` days, or any custom length (`1–3,650`).
  - Live target calculation preview and configurable currency (`INR ₹`, `USD $`, `EUR €`, `GBP £`).
  - Optional daily reminder preference and custom time per challenge.
- **Interactive Savings Grid**
  - Responsive number grid with **All / Available / Selected** filters and numeric search for large challenges.
  - Multi-select staging with a floating/sticky selection summary bar, date picker, and confirmation sheet.
  - Tap a pending number a second time to deselect it immediately.
  - Tap a saved number within **18 hours** to undo it (with confirmation).
  - Transactional saves prevent duplicate selections inside the same challenge.
- **18-Hour Undo Window**
  - Newly saved entries can be undone for **18 hours** from their creation timestamp.
  - After 18 hours, entries are visually darkened with a lock icon and blocked from deletion in both the UI and database repository layer.
- **Savings Streaks**
  - Tracks **current streak** (consecutive calendar days ending today or yesterday) and **longest streak** dynamically from saved entries.
  - Multiple entries on the same calendar date count as one streak day.
  - Displayed compactly inside the dashboard summary card, challenge list badges, challenge details, and completion screen.
- **Compact Dashboard & Recent Activity**
  - Hero summary card showing current savings, `Started <date>` / `Not started` pill, progress bar, target, remaining amount, and streak.
  - Recent Activity section with calendar date badges, entry counts, saved amount pills, and daily totals.
- **Multiple Challenges & Completion**
  - Create, manage, switch between, and delete multiple independent challenges.
  - Challenge Details view shows progress metadata, streaks, reminder toggle, and a **day-by-day savings log**.
  - Completion celebration screen with total saved, start/completion dates, duration, and longest streak.
- **Savings History**
  - Date-grouped savings log (newest first) with daily totals, entry chips, challenge filter, and 18-hour undo lock indicators.
- **Offline Local Notifications**
  - Consolidated daily reminder (default **8:00 PM**) using `flutter_local_notifications`, `timezone`, and `flutter_timezone`.
  - Automatically skips today's reminder when a saving is already logged for today's local date, and reconciles on app open, resume, save, delete, and settings changes.
- **Responsive Mobile, Tablet & Web UI**
  - Bottom `NavigationBar` on mobile (`< 840px`), compact `NavigationRail` on tablets (`840–1179px`), and extended `NavigationRail` on desktop/web (`≥ 1180px`).
  - Two-column desktop dashboard layout (`≥ 1000px`) with centered max-width containers across all screens.
- **Theming & Privacy**
  - System / Light / Dark modes using the Rupee365 palette (Forest Green `#063B2C`, Emerald Green `#16A765`, Lime Green `#9BEA35`, Gold `#F5C542`).
  - Zero login, zero Firebase, zero analytics, and zero cloud backend.

---

## Tech Stack

| Layer | Technology |
| --- | --- |
| Framework | Flutter (Dart `^3.12.2`) |
| State Management | `flutter_riverpod` `^3.5.0` |
| Navigation | `go_router` `^18.2.1` |
| Local Database | `drift` `^2.36.0` + `drift_flutter` `^0.3.1` (SQLite / WASM on Web) |
| Preferences | `shared_preferences` `^2.5.6` |
| Notifications | `flutter_local_notifications` `^23.2.0`, `timezone` `^0.11.2`, `flutter_timezone` `^5.1.1` |
| Formatting | `intl` `^0.20.2` |
| Icons | `flutter_launcher_icons` `^0.14.4` |

---

## Project Architecture

Feature-first clean architecture under `lib/`:

```text
lib/
  main.dart
  app/
    app.dart                  # Root MaterialApp.router, theme mode, lifecycle notification sync
    router/                   # GoRouter routes & responsive NavigationBar / NavigationRail shell
    theme/                    # Color palette, dimensions, text styles, light & dark themes
  core/
    constants/                # App constants, presets, undo window, notification defaults
    database/                 # Drift AppDatabase & tables (challenges, savings)
    errors/                   # Typed AppException hierarchy (incl. UndoWindowExpiredException)
    extensions/               # BuildContext & DateTime helpers
    services/                 # StorageService, NotificationService, Riverpod core providers
    utils/                    # CurrencyFormatter, DateFormatter, Validators
  shared/
    enums/                    # ChallengeStatus, NumberFilter, NumberItemState
    widgets/                  # Reusable cards, buttons, dialogs, progress bar, responsive container, logo
  features/
    onboarding/               # 3-step intro walkthrough
    dashboard/                # Compact summary card, streak, recent activity, switcher, number grid
    challenge/                # Data/domain/presentation for challenge CRUD, details, list, completion
    savings/                  # Data/domain/presentation for transactional saves, history, 18h undo lock
    notifications/            # Reminder settings screen & reconciliation notifier
    settings/                 # Theme, default currency, privacy & about screens
```

---

## Local Database Schema

Drift SQLite database (`schemaVersion = 1`, `PRAGMA foreign_keys = ON`):

- **`challenges`**
  - `id` (PK, autoincrement)
  - `name`
  - `challenge_length`
  - `currency_code` (default `'INR'`)
  - `target_amount` (`N × (N + 1) / 2`)
  - `start_date` (nullable until first saving entry)
  - `created_at`
  - `completed_at` (nullable)
  - `status` (`not_started` | `active` | `completed`)
  - `reminder_enabled`, `reminder_hour`, `reminder_minute`
- **`savings`**
  - `id` (PK, autoincrement)
  - `challenge_id` (FK → `challenges.id`, `ON DELETE CASCADE`)
  - `selected_number`
  - `saved_at` (normalized local calendar date)
  - `created_at` (exact timestamp used for the 18-hour undo window)
  - Unique constraint on `(challenge_id, selected_number)`
  - Index: `idx_savings_challenge_saved_at`

Calculated totals (`currentSavings`, `remainingSavings`, `completedEntries`, `progressPercentage`, `currentStreak`, `longestStreak`) are computed dynamically in the domain layer and never duplicated in the database.

---

## Getting Started

### Prerequisites
- Flutter SDK (tested with Flutter `3.44.8` / Dart `3.12.2`)
- Android Studio / Xcode for mobile builds, or Chrome/Edge for Web preview

### Setup & Run

```bash
# 1. Install dependencies
flutter pub get

# 2. (Optional) Regenerate Drift database code after table changes
dart run build_runner build

# 3. (Optional) Regenerate Android, iOS & Web launcher icons
dart run flutter_launcher_icons

# 4. Run on a connected device or emulator
flutter run

# Or run on Web (uses bundled web/sqlite3.wasm and web/drift_worker.js)
flutter run -d chrome
```

---

## Testing & Verification

```bash
dart format lib test
flutter analyze
flutter test -r expanded
```

Test suites cover:
- `test/unit/calculate_challenge_progress_test.dart` — Triangular target formula, number generation, out-of-order totals, duplicate guards, completion, and streak edge cases.
- `test/unit/database_persistence_test.dart` — In-memory Drift SQLite persistence, delayed start date, duplicate rejection, range validation, completion/revert transitions, multi-challenge isolation, cascade delete, and 18-hour undo lock enforcement.
- `test/unit/validators_and_grouping_test.dart` — Input validation, INR formatting, date grouping, 18-hour undo window helpers, and notification schedule computation.
- `test/widget/app_flows_test.dart` — Onboarding flow, live challenge creation previews, multi-number dashboard selection, desktop/web `NavigationRail` layout, 18-hour locked history chips, and grid double-tap toggle/undo.

---

## Platform Notes

- **Android Notifications**: Uses `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, and `AndroidScheduleMode.inexactAllowWhileIdle` with core library desugaring enabled in `android/app/build.gradle.kts`. Delivery timing may vary slightly on devices with aggressive battery optimization.
- **Flutter Web**: Uses `drift_flutter` with `DriftWebOptions` backed by `web/sqlite3.wasm` and `web/drift_worker.js` for local browser storage. Local scheduled notifications apply only on Android and iOS devices.
