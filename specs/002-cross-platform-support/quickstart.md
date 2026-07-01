# Quickstart: Cross-Platform Support (iOS + Android)

**Date**: 2026-06-29 | **Project root**: `debit_book/`

## Prerequisites

- Flutter SDK ≥ 3.22 (`flutter --version`)
- iOS: Xcode + a simulator or device (iOS 15+)
- Android: Android Studio / SDK + an emulator or device (Android 8.0 / API 26+; use API 33+ to exercise the notification-permission prompt)
- `flutter doctor` shows no blocking issues for both toolchains

## Setup

```bash
cd debit_book
flutter pub get
```

## Static checks & tests

```bash
flutter analyze
flutter test
```

Expected: analyze clean; all existing tests pass plus new tests for notification fallback and UI states (empty state, validation, delete confirmation).

## Run

```bash
# iOS
flutter run -d ios

# Android (API 33+ emulator recommended to see the permission prompt)
flutter run -d android
```

## Validation Scenarios

### A. Android feature parity (US1)
1. Add a loan (name, amount, due date) → appears in list.
2. Edit it, mark returned, delete another → all persist after `flutter run` restart / cold start.
3. Open Stats → totals grouped by borrower, descending, active-only.
**Pass**: behavior matches iOS.

### B. Android reliable reminders (US2 / FR-004,005,006)
1. First loan on API 33+ → notification-permission prompt appears with rationale; grant it.
2. Create a loan due **today**, then advance device clock / set due time near now → reminder fires naming borrower + amount.
3. **Reboot the Android device/emulator** before due time → reminder still fires (boot receiver works).
4. Revoke exact-alarm permission in system settings → create another due-today loan → reminder still fires the same day (inexact fallback, no crash).
**Pass**: all reminders fire; no silent failure.

### C. iOS no regression (US3)
1. Run full flow on iOS; run `flutter test`.
2. Create due-today loan → reminder fires as before.
**Pass**: identical to pre-change behavior.

### D. Friendly UI (US4 / FR-009..FR-014)
1. Fresh install, no data → list and stats show friendly empty state with a CTA.
2. Try saving with empty name / empty / zero / negative amount → inline field errors; save blocked.
3. Delete a loan → confirmation dialog; Cancel aborts, Delete removes and shows SnackBar with Undo.
4. View list with active / due-today / overdue / returned loans → each visually distinct.
5. Toggle system dark mode → UI remains legible and consistent on both platforms.
**Pass**: all guidance, confirmations, feedback, and state styling present and consistent.

## Permission recovery check (FR-008)
1. Deny notification permission at prompt → app still opens, all non-reminder features work.
2. A non-blocking hint explains how to enable reminders later → tapping it opens system settings.
**Pass**: app fully usable without notifications.

## Cleanup

No temporary data or services created. Uninstall the app to reset local SQLite storage if needed.

## References

- Service contracts: `contracts/services.md`
- Data model: `data-model.md`
- Platform/permission decisions: `research.md`
