# Research: Cross-Platform Support (iOS + Android)

**Date**: 2026-06-29

## Context

The existing codebase already builds on iOS and shares all Dart business logic. `android/` is scaffolded and `notification_service.dart` already contains Android code branches. Research focuses on the gaps that prevent reliable Android behavior and on a friendly cross-platform UX, without re-litigating storage/state decisions from spec 001 (those stand: sqflite, ChangeNotifier/setState, basic Navigator).

## Decision 1: Android notification permissions & manifest

**Decision**: Add the following to `android/app/src/main/AndroidManifest.xml`:
- `android.permission.POST_NOTIFICATIONS` (Android 13 / API 33+ runtime permission)
- `android.permission.SCHEDULE_EXACT_ALARM` and `android.permission.USE_EXACT_ALARM` (Android 12 / API 31+ for exact alarms)
- `android.permission.RECEIVE_BOOT_COMPLETED` (reschedule after reboot)
- `flutter_local_notifications` receivers inside `<application>`:
  - `ScheduledNotificationReceiver`
  - `ScheduledNotificationBootReceiver` with `BOOT_COMPLETED`, `QUICKBOOT_POWERON`, and `MY_PACKAGE_REPLACED` intent filters

**Rationale**: Without `POST_NOTIFICATIONS` the user is never asked on modern Android and notifications are silently suppressed. Without the boot receiver + `RECEIVE_BOOT_COMPLETED`, scheduled alarms are wiped on reboot (spec US2 / FR-005). Exact-alarm permissions are required for `exactAllowWhileIdle`.

**Rejected alternatives**: Relying on inexact alarms only — rejected because users expect a same-day morning reminder; we still keep inexact as a *fallback*, not the default.

## Decision 2: Exact-alarm fallback strategy

**Decision**: Attempt `AndroidScheduleMode.exactAllowWhileIdle`. If exact-alarm permission is not granted/available (Android 12+ can deny or revoke `SCHEDULE_EXACT_ALARM`), catch the failure and reschedule with `AndroidScheduleMode.inexactAllowWhileIdle`.

**Rationale**: Satisfies FR-006 — reminder fires on the correct day even if timing is approximate, rather than throwing/failing silently. iOS is unaffected (no exact-alarm concept).

**Rejected alternatives**: Forcing the user to a system settings screen and blocking until granted — too aggressive for a friendly UX; we surface it as optional guidance instead.

## Decision 3: Unified permission UX via permission_handler

**Decision**: Add `permission_handler` (^11.x) to centralize runtime permission requests and to open app-settings/exact-alarm settings when the user wants to enable reminders later. Wrap usage in a `PermissionHelper` util that exposes platform-neutral methods (`ensureNotificationPermission()`, `ensureExactAlarmCapability()`), each returning a status the UI can act on.

**Rationale**: `flutter_local_notifications` can request notification permission, but `permission_handler` gives a consistent API and a clean way to deep-link into settings for the "enable later" edge case (FR-008). It is the de-facto standard, well-maintained.

**Rejected alternatives**: Plugin-only permission handling — works for the first prompt but awkward for the "denied → guide to settings" recovery path.

## Decision 4: Startup flow

**Decision**: In `main.dart`, initialize notifications, then request permission **non-blockingly** — the app must reach the loan list even if permission is denied (FR-008). Move the permission rationale to first-loan-creation context where it is most meaningful, with a soft prompt, rather than a hard gate at launch.

**Rationale**: Friendly UX (US4) + parity. Current `main.dart` already requests at startup; we keep init there but make the rationale contextual and non-blocking.

## Decision 5: Friendly UI approach (no redesign)

**Decision**: Use Material 3 (already enabled) with both light and dark `ColorScheme.fromSeed` themes driven by system `ThemeMode.system`. Introduce:
- A reusable `EmptyState` widget (icon + message + primary action) for list and stats.
- Field-level `validator` messages in the form (TextFormField + Form).
- `AlertDialog` confirmation before delete, with Cancel/Delete.
- `SnackBar` feedback after save / mark-returned / delete (with Undo on delete where feasible).
- `LoanCard` state styling: active (neutral), due-today (amber accent + "Due today"), overdue (red accent + "Overdue"), returned (muted + strikethrough/"Returned" chip).

**Rationale**: Directly maps to US4 / FR-009..FR-014 while honoring Principle II (no heavy redesign or new design system). Material adaptive widgets render natively-appropriate on both platforms.

**Rejected alternatives**: Platform-specific Cupertino vs Material forks — rejected for maintenance cost; Material 3 is acceptable and consistent on both, satisfying the "consistent UI" requirement.

## Decision 6: Android minimum SDK

**Decision**: Set `minSdk = 26` (Android 8.0). Flutter's default may be lower; pin explicitly because notification channels (API 26) and modern scheduling assumptions rely on it.

**Rationale**: API 26 introduced notification channels (already referenced as `loan_due_channel`). Below 26 the channel/importance model differs and is not worth supporting for an MVP audience.

**Rejected alternatives**: minSdk 21 — would require legacy notification handling and broaden test surface for negligible user gain.

## Package Summary (delta from spec 001)

| Package | Version | Purpose | Status |
|---------|---------|---------|--------|
| `sqflite` | ^2.4.0 | Local SQLite | unchanged |
| `flutter_local_notifications` | ^18.0.0 | Scheduled notifications | unchanged (now exercise Android paths) |
| `timezone` | ^0.10.0 | TZDateTime scheduling | unchanged |
| `intl` | ^0.19.0 | Date/currency formatting | unchanged |
| `permission_handler` | ^11.x | Unified runtime permission + settings deep-link | **NEW** |

## Open Items for Tasks Phase

- Confirm exact `flutter_local_notifications` v18 receiver class paths in manifest (verify against installed plugin version during implementation).
- Decide Undo window length for delete SnackBar (default 4s).
