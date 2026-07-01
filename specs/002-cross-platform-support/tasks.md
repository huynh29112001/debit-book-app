# Tasks: Cross-Platform Support (iOS + Android) with Friendly UI

**Input**: Design documents from `specs/002-cross-platform-support/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/services.md, quickstart.md

**Tests**: INCLUDED — Constitution Principle IV mandates test coverage and spec US3/FR-015 requires a green suite with no regressions.

**Project root**: `debit_book/` (Flutter). All paths below are relative to repository root.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: US1–US4 maps to user stories in spec.md
- Exact file paths included in each task

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Add cross-platform dependency and pin Android build config

- [X] T001 Add `permission_handler: ^11.3.1` to dependencies in `debit_book/pubspec.yaml` and update the `description` to reflect iOS + Android
- [X] T002 [P] Pin `minSdk = 26`, set a real `applicationId` (replace `com.example.debit_book`), and confirm `compileSdk`/`targetSdk` in `debit_book/android/app/build.gradle.kts`
- [X] T003 Run `flutter pub get` in `debit_book/` to resolve new dependency
- [X] T004 [P] Capture a clean baseline: run `flutter analyze` and `flutter test` in `debit_book/` and record current passing state

**Checkpoint**: Dependencies resolved, Android build config pinned.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Cross-platform notification init and the permission abstraction that multiple stories depend on

**⚠️ CRITICAL**: Blocks US1 and US2.

- [X] T005 Update `NotificationService.init()` to configure the Android notification channel (`loan_due_channel`, high importance) and iOS Darwin settings, and initialize the timezone database, in `debit_book/lib/services/notification_service.dart`
- [X] T006 [P] Create `PermissionHelper` (`ensureNotificationPermission()`, `ensureExactAlarmCapability()`, `openSettings()`, `PermissionOutcome` enum) per `contracts/services.md` in `debit_book/lib/utils/permission_helper.dart`

**Checkpoint**: Notification init is cross-platform; permission abstraction available.

---

## Phase 3: User Story 1 - Use Every Existing Feature on Android (Priority: P1) 🎯 MVP

**Goal**: Full feature parity (create, view, edit, delete, mark returned, statistics) running on Android with local persistence.

**Independent Test**: Install on Android; create/edit/return/delete loans and open stats; confirm persistence across cold start and parity with iOS (quickstart scenario A).

- [ ] T007 [US1] **(BLOCKED — needs Android device/emulator)** Build and launch on Android (`flutter run -d android`); confirm list, form, and stats screens render and navigation works in `debit_book/lib/main.dart`
- [X] T008 [P] [US1] Verify SQLite persistence on Android: add/edit/return/delete then cold-start; add/extend persistence widget test in `debit_book/test/screens/loan_list_screen_test.dart`
- [X] T009 [P] [US1] Add/extend stats aggregation test (grouped, descending, active-only) — implemented in `debit_book/test/services/database_service_test.dart` (DB-level; correct layer for ordering/active-only)
- [ ] T010 [US1] **(BLOCKED — manual device validation)** Execute quickstart Validation Scenario A (Android feature parity) and record results against `specs/002-cross-platform-support/quickstart.md`

**Checkpoint**: Android has full non-reminder feature parity — MVP increment.

---

## Phase 4: User Story 2 - Reliable Due-Date Reminders on Android (Priority: P1)

**Goal**: Reminders fire on the correct day on Android, survive reboot, prompt for permission, and degrade to inexact when exact alarms are restricted.

**Independent Test**: On Android 13+, grant permission, create a due-today loan, reboot device, confirm reminder still fires; revoke exact-alarm and confirm same-day fallback (quickstart scenario B).

- [X] T011 [US2] Add `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, and `RECEIVE_BOOT_COMPLETED` permissions to `debit_book/android/app/src/main/AndroidManifest.xml`
- [X] T012 [US2] Register `flutter_local_notifications` receivers (`ScheduledNotificationReceiver`, and `ScheduledNotificationBootReceiver` with `BOOT_COMPLETED`/`QUICKBOOT_POWERON`/`MY_PACKAGE_REPLACED` intent filters) inside `<application>` in `debit_book/android/app/src/main/AndroidManifest.xml`
- [X] T013 [US2] Implement exact→inexact fallback in `scheduleDueDateNotification()` (try `exactAllowWhileIdle`, catch and retry with `inexactAllowWhileIdle`) and add `canScheduleExactAlarms()` in `debit_book/lib/services/notification_service.dart`
- [X] T014 [US2] Wire a contextual, non-blocking permission request via `PermissionHelper` into the first-loan-creation flow in `debit_book/lib/screens/loan_form_screen.dart`
- [X] T015 [P] [US2] Add unit tests for scheduling fallback, past-due skip, and cancel/reschedule-on-edit in `debit_book/test/services/notification_service_test.dart`
- [ ] T016 [US2] **(BLOCKED — manual device + reboot validation)** Execute quickstart Validation Scenario B (reminders, reboot persistence, exact-alarm fallback) and record results

**Checkpoint**: Android reminders are reliable and reboot-persistent.

---

## Phase 5: User Story 3 - Maintain Full iOS Behavior (Priority: P1)

**Goal**: No regression to existing iOS features or reminders after cross-platform changes.

**Independent Test**: Run full test suite green; perform all flows on iOS including a due-today reminder (quickstart scenario C).

- [ ] T017 [US3] **(PARTIAL — code verified; iOS build BLOCKED, needs macOS/Xcode)** iOS `AppDelegate.swift` confirmed to set `UNUserNotificationCenter` delegate and register plugins; `Info.plist` unchanged. Build via `flutter run -d ios` still pending on macOS — `debit_book/ios/Runner/`
- [X] T018 [US3] Run full `flutter test` suite in `debit_book/` and confirm zero regressions versus the T004 baseline (28 pass, was 24)
- [ ] T019 [US3] **(BLOCKED — needs iOS device/simulator)** Execute quickstart Validation Scenario C (iOS no-regression incl. reminder) and record results

**Checkpoint**: iOS confirmed unchanged.

---

## Phase 6: User Story 4 - Friendly, Consistent User Interface (Priority: P2)

**Goal**: Clear empty states, field validation, delete confirmation, action feedback, distinct loan-state styling, and light/dark theme consistency on both platforms.

**Independent Test**: Walk first launch, empty states, invalid input, delete, and dark mode on both platforms (quickstart scenario D + permission recovery).

- [X] T020 [P] [US4] Create reusable `EmptyState` widget (icon + message + primary CTA) in `debit_book/lib/widgets/empty_state.dart`
- [X] T021 [US4] Add light and dark `ColorScheme.fromSeed` themes with `themeMode: ThemeMode.system` in `debit_book/lib/main.dart`
- [X] T022 [P] [US4] Add field-level `validator` messages (name required, amount required/positive, due date required) using `Form`/`TextFormField` in `debit_book/lib/screens/loan_form_screen.dart` (verified existing validators; added decimal keyboard)
- [X] T023 [US4] Add `AlertDialog` delete confirmation (Cancel default / destructive Delete) plus a delete `SnackBar` with ~4s Undo in `debit_book/lib/screens/loan_list_screen.dart`
- [X] T024 [US4] Add `SnackBar` feedback for save and mark-returned actions in `debit_book/lib/screens/loan_form_screen.dart` and `debit_book/lib/screens/loan_list_screen.dart`
- [X] T025 [P] [US4] Style distinct loan states (active / due-today / overdue / returned — color, label, icon, strikethrough) legible in light+dark in `debit_book/lib/widgets/loan_card.dart`
- [X] T026 [US4] Wire `EmptyState` into the no-data branches of `debit_book/lib/screens/loan_list_screen.dart` and `debit_book/lib/screens/stats_screen.dart`
- [X] T027 [US4] Make startup permission flow non-blocking (reach loan list even if denied) and add a non-blocking "enable reminders later" hint that calls `PermissionHelper.openSettings()` in `debit_book/lib/main.dart`
- [X] T028 [P] [US4] Add widget tests for empty state, form validation errors, and delete-confirmation dialog in `debit_book/test/screens/loan_form_screen_test.dart` and `debit_book/test/screens/loan_list_screen_test.dart`
- [ ] T029 [US4] **(BLOCKED — manual device validation)** Execute quickstart Validation Scenario D and the permission-recovery check (FR-008) and record results

**Checkpoint**: Friendly, consistent UI verified on both platforms.

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: Final consistency, docs, and full validation

- [X] T030 [P] Ensure `flutter analyze` is clean across the project in `debit_book/`
- [X] T031 [P] Update `debit_book/README.md` with iOS + Android run/build instructions
- [ ] T032 **(BLOCKED — needs both iOS + Android devices/emulators)** Run the complete `specs/002-cross-platform-support/quickstart.md` end-to-end on one iOS and one Android device/emulator and confirm all SC criteria (SC-001..SC-007)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies — start immediately.
- **Foundational (Phase 2)**: Depends on Setup. BLOCKS US1 and US2.
- **US1 (Phase 3)**: Depends on Foundational. Largely verification + tests (logic already shared).
- **US2 (Phase 4)**: Depends on Foundational. Independent of US1.
- **US3 (Phase 5)**: Best run after US2 manifest/service changes land, to confirm no iOS regression; depends on Foundational.
- **US4 (Phase 6)**: Depends on Foundational; independent of US1–US3 (touches UI files), can run in parallel with them.
- **Polish (Phase 7)**: After all desired stories complete.

### User Story Dependencies

- **US1 (P1)**: After Foundational. No dependency on other stories.
- **US2 (P1)**: After Foundational. No dependency on other stories.
- **US3 (P1)**: After Foundational. Validates the others didn't regress iOS; logically last among the P1 set.
- **US4 (P2)**: After Foundational. Independent UI layer.

### Within Each User Story

- Tests marked [P] can be written alongside implementation.
- Manifest permissions (T011) before receivers (T012) before service fallback validation.
- `EmptyState` (T020) before wiring it in (T026); themes (T021) before state styling visual check.

### Parallel Opportunities

- Setup: T002 and T004 in parallel with T001.
- Foundational: T006 in parallel with T005 (different files).
- US4: T020, T022, T025, T028 are parallelizable (different files).
- US1, US2, and US4 can be staffed in parallel once Phase 2 completes.

---

## Parallel Example: User Story 4

```bash
# Different files, no interdependencies — run together:
Task: "Create EmptyState widget in debit_book/lib/widgets/empty_state.dart"        # T020
Task: "Add field validators in debit_book/lib/screens/loan_form_screen.dart"        # T022
Task: "Style loan states in debit_book/lib/widgets/loan_card.dart"                  # T025
Task: "Add widget tests in debit_book/test/screens/*.dart"                          # T028
```

---

## Implementation Strategy

### MVP First (US1 + US2)

1. Phase 1 Setup → Phase 2 Foundational.
2. Phase 3 (US1): Android feature parity → validate.
3. Phase 4 (US2): Android reliable reminders → validate (reboot test).
4. Phase 5 (US3): confirm iOS no-regression.
5. **STOP and VALIDATE**: full-featured cross-platform app with reliable reminders = shippable MVP.

### Incremental Delivery

1. Setup + Foundational → ready.
2. US1 → Android parity (demo).
3. US2 → reliable reminders (demo).
4. US3 → iOS regression sign-off.
5. US4 → friendly UI polish (demo).
6. Polish → docs + full quickstart.

---

## Notes

- [P] = different files, no dependencies.
- The shared Dart business logic (Loan model, DatabaseService, LoanService, stats) needs no changes — this feature is platform config + notification reliability + UX polish.
- No DB migration: `loans` schema is unchanged.
- Verify new tests fail before implementing where practical; keep the suite green per US3.
- Reboot-persistence (T012/T016) and dark-mode legibility (T025) require on-device/emulator manual checks — they cannot be fully covered by `flutter test`.
- Commit after each task or logical group; stop at any checkpoint to validate independently.
