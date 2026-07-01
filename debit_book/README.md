# Debit Book

A cross-platform (iOS + Android) Flutter app for tracking personal loans (money you've lent) with due-date reminder notifications. Offline-first — all data stays on-device.

## Features

- Record loans (borrower, amount, due date, notes)
- View loans with distinct states: active, due today, overdue, returned
- Due-date reminders via local notifications
  - Android: reboot-persistent; falls back to inexact timing when exact alarms are restricted
  - iOS: native scheduled notifications
- Mark loans as returned, edit, and delete (with confirmation + undo)
- Statistics grouped by borrower (active loans only)
- Friendly UI: empty states, field validation, action feedback, light/dark themes

## Requirements

- Flutter SDK ≥ 3.22 (stable)
- iOS 15+ (Xcode) and/or Android 8.0+ / API 26+ (Android Studio / SDK)

## Setup

```bash
cd debit_book
flutter pub get
```

## Run

```bash
flutter run -d ios       # iOS simulator/device
flutter run -d android   # Android emulator/device (API 33+ to see the notification prompt)
```

## Build

```bash
flutter build ios        # iOS
flutter build apk        # Android APK
```

## Test & Lint

```bash
flutter analyze
flutter test
```

## Permissions (Android)

Reminders require notification permission (Android 13+) and, for exact-time delivery, exact-alarm permission (Android 12+). The app requests notification permission contextually when you create your first loan, and remains fully usable for all other features if reminders are denied. Reminders survive device reboots.

## Project Structure

```
lib/
├── main.dart                 # App entry, themes, navigation
├── models/                   # Loan, BorrowerStats
├── services/                 # DatabaseService (sqflite), NotificationService
├── utils/                    # PermissionHelper
├── screens/                  # Loan list, loan form, stats
└── widgets/                  # LoanCard, EmptyState
```

See `specs/002-cross-platform-support/` for the full specification, plan, and validation guide.
