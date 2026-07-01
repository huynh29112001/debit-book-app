# Implementation Plan: Cross-Platform Support (iOS + Android) with Friendly UI

**Branch**: `002-cross-platform-support` | **Date**: 2026-06-29 | **Spec**: `specs/002-cross-platform-support/spec.md`

**Input**: Feature specification from `specs/002-cross-platform-support/spec.md`

## Summary

Extend the existing Flutter loan-tracker — currently complete on iOS — to run with full feature parity on Android, and polish the UI to be friendly and consistent across both platforms. The business logic (loan CRUD, statistics, reminder scheduling) is already shared Dart and platform-agnostic. The real work is: (1) Android platform configuration so scheduled local notifications fire reliably, survive reboot, and degrade gracefully when exact alarms are restricted; (2) a single notification-permission/exact-alarm flow that works on both platforms; and (3) UX polish — empty states, field-level validation messages, delete confirmations, action feedback (SnackBars), distinct loan-state styling, and light/dark theme adaptiveness. No backend, no new business features.

## Technical Context

**Language/Version**: Dart 3.x (Flutter SDK ≥3.22, stable)

**Primary Dependencies**: sqflite, flutter_local_notifications (^18.x), timezone, intl, path, permission_handler (new — for unified runtime permission UX)

**Storage**: SQLite via sqflite (single `loans` table) — unchanged, already cross-platform

**Testing**: `flutter test` (unit + widget). Existing iOS tests must continue passing; add tests for permission/fallback logic and UI states. Manual device validation for reboot-persistence.

**Target Platform**: iOS 15+ AND Android 8.0+ (API 26+)

**Project Type**: Mobile app (single shared Flutter codebase, two platform targets)

**Performance Goals**: App launch < 2s, all CRUD operations < 1s (unchanged from MVP)

**Constraints**: Offline-only, no network, < 50MB storage footprint, no regression to iOS behavior

**Scale/Scope**: Single user, ~100s of loans, 3 screens. This feature touches: Android manifest/gradle config, `NotificationService`, `main.dart` startup flow, and UI polish across the 3 screens + `LoanCard`.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Status | Notes |
|-----------|--------|-------|
| I. Offline-First | ✅ Pass | No network introduced; SQLite local storage retained. |
| II. Simplicity | ✅ Pass | Reuse shared codebase; add only `permission_handler`. No new state-management framework. |
| III. iOS-Only | ⚠️ **Amended** | This feature's explicit purpose is cross-platform (spec FR-016). Constitution Principle III amended to "Cross-Platform (iOS + Android)". See Complexity Tracking. |
| IV. Test Coverage | ✅ Plan | Add tests for permission/exact-alarm fallback and UI states; keep existing suite green. |
| V. Single Responsibility | ✅ Pass | One file per model/service/screen retained; UX helpers kept small and focused. |

**Resolution for Principle III**: The constitution is being amended (version bump) as an intentional, user-requested scope change, not an unjustified violation. This is the correct SpecKit path: governance doc updated to match new direction. Gate passes post-amendment.

## Project Structure

### Documentation (this feature)

```text
specs/002-cross-platform-support/
├── plan.md              # This file
├── research.md          # Phase 0 — Android notification/permission decisions
├── data-model.md        # Phase 1 — entities (unchanged Loan; Reminder behavior notes)
├── quickstart.md        # Phase 1 — cross-platform run & validation guide
├── contracts/
│   └── services.md      # Phase 1 — updated NotificationService contract
├── checklists/
│   └── requirements.md  # Spec quality checklist (from /speckit.specify)
└── tasks.md             # Phase 2 — /speckit.tasks output (NOT created here)
```

### Source Code (repository root)

```text
debit_book/
├── lib/
│   ├── main.dart                         # MODIFY: startup permission/exact-alarm flow, theme (light+dark)
│   ├── models/
│   │   ├── loan.dart                     # unchanged
│   │   └── borrower_stats.dart           # unchanged
│   ├── services/
│   │   ├── database_service.dart         # unchanged (already cross-platform)
│   │   └── notification_service.dart     # MODIFY: exact→inexact fallback, permission helpers, channel
│   ├── screens/
│   │   ├── loan_list_screen.dart         # MODIFY: empty state, delete confirm, SnackBar feedback
│   │   ├── loan_form_screen.dart         # MODIFY: field-level validation messages
│   │   └── stats_screen.dart             # MODIFY: empty state
│   ├── widgets/
│   │   ├── loan_card.dart                # MODIFY: distinct active/due-today/overdue/returned styling
│   │   └── empty_state.dart              # NEW: reusable friendly empty-state widget
│   └── utils/
│       └── permission_helper.dart        # NEW: unified permission/exact-alarm request + rationale
├── android/
│   └── app/src/main/AndroidManifest.xml  # MODIFY: POST_NOTIFICATIONS, SCHEDULE/USE_EXACT_ALARM,
│                                         #         RECEIVE_BOOT_COMPLETED + FLN receivers
├── ios/                                  # verify Info.plist / capability unchanged & working
└── test/
    ├── models/                           # existing
    ├── services/
    │   └── notification_service_test.dart # ADD: fallback + cancel/reschedule coverage
    └── screens/                          # ADD/EXTEND: empty state, validation, delete-confirm widget tests
```

**Structure Decision**: Keep the existing single Flutter project with flat `lib/` layout. Add two small files (`widgets/empty_state.dart`, `utils/permission_helper.dart`) to keep UI/permission concerns single-responsibility. All platform differences are handled by Flutter's plugin layer plus Android manifest config — no per-platform Dart forks.

## Complexity Tracking

| Item | Why Needed | Simpler Alternative Rejected Because |
|------|------------|--------------------------------------|
| Amend Constitution Principle III (iOS-Only → Cross-Platform) | User explicitly requested Android + iOS; spec FR-016 mandates governance alignment | Leaving it "iOS-Only" would make every Android change a standing violation; ignoring governance defeats the constitution's purpose |
| Add `permission_handler` dependency | Android 13+ runtime notification permission and Android 12+ exact-alarm settings need a clean, unified request/rationale flow across platforms | Hand-rolling per-platform channels via `flutter_local_notifications` alone is more error-prone for the exact-alarm settings intent; the package is the de-facto standard |

No other deviations. Architecture stays minimal per Principle II.
