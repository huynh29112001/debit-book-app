# Service Contracts: Cross-Platform Support

**Date**: 2026-06-29

Builds on spec 001 contracts. `LoanService` / `BorrowerStats` are **unchanged** (already platform-agnostic). Changes are concentrated in `NotificationService` and a new `PermissionHelper`.

## LoanService (unchanged)

See `specs/001-debit-book-mvp/contracts/services.md`. No signature changes. Behavior must be identical on Android.

## NotificationService (updated)

```dart
abstract class NotificationService {
  /// Initialize the plugin (Android channel + iOS Darwin settings) and timezone db.
  Future<void> init();

  /// Schedule a notification for a loan's due date at 09:00 local time.
  /// Uses loan.id as notification ID. No-op if due date already passed.
  /// Android: attempts exact scheduling; on permission failure, falls back
  /// to inexact (still fires the correct day).
  Future<void> scheduleDueDateNotification(Loan loan);

  /// Cancel a scheduled notification for a loan.
  Future<void> cancelNotification(int loanId);

  /// Request OS notification permission. Returns true if granted.
  /// iOS: Darwin alert/badge/sound. Android 13+: POST_NOTIFICATIONS.
  Future<bool> requestPermissions();

  /// Whether exact alarms can be scheduled (Android 12+). Always true on iOS.
  Future<bool> canScheduleExactAlarms();
}
```

### New behavior contract

1. `scheduleDueDateNotification` MUST NOT throw when exact-alarm permission is unavailable; it MUST retry with inexact mode.
2. Reminders MUST survive reboot on Android (manifest boot receiver) — verified manually per quickstart.
3. All four loan operations keep the same notification side-effects as MVP (see Integration Rules).

## PermissionHelper (new)

```dart
class PermissionHelper {
  /// Ensure notification permission; prompts if undetermined.
  /// Returns one of: granted, denied, permanentlyDenied.
  Future<PermissionOutcome> ensureNotificationPermission();

  /// Ensure exact-alarm capability (Android). Returns granted on iOS.
  /// On Android, may deep-link to the exact-alarm system settings on request.
  Future<PermissionOutcome> ensureExactAlarmCapability();

  /// Open the OS app settings (for "enable reminders later" recovery).
  Future<void> openSettings();
}

enum PermissionOutcome { granted, denied, permanentlyDenied }
```

## Integration Rules (unchanged from MVP, now cross-platform)

1. **Create loan** → `LoanService.createLoan()` then `NotificationService.scheduleDueDateNotification()` (skip if past due).
2. **Mark returned** → `LoanService.markAsReturned()` then `NotificationService.cancelNotification()`.
3. **Delete loan** → `NotificationService.cancelNotification()` then `LoanService.deleteLoan()`.
4. **Edit (due date changed)** → cancel → `updateLoan()` → reschedule.

## UX Contracts (friendly UI)

- **Empty state** (`EmptyState` widget): icon + message + primary CTA. Shown on list and stats when no data.
- **Validation**: each invalid field shows an inline, specific message; save blocked until valid.
- **Delete confirmation**: `AlertDialog` with Cancel (default) and Delete (destructive). Delete only proceeds on explicit confirm.
- **Action feedback**: `SnackBar` after save / mark-returned / delete; delete SnackBar offers Undo (~4s).
- **Loan-state styling** (`LoanCard`): visually distinct active / due-today / overdue / returned, legible in light and dark themes.
