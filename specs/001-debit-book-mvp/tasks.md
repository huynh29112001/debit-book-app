# Tasks: Debit Book MVP

**Input**: Design documents from `specs/001-debit-book-mvp/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/services.md

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to

---

## Phase 1: Setup

**Purpose**: Project initialization and dependency configuration

- [x] T001 Create Flutter project with `flutter create --platforms=ios --org com.debitbook debit_book`
- [x] T002 Add dependencies to pubspec.yaml: sqflite, path, flutter_local_notifications, timezone, intl, sqflite_common_ffi (dev)
- [x] T003 [P] Create directory structure: `lib/models/`, `lib/services/`, `lib/screens/`, `lib/widgets/`, `test/models/`, `test/services/`
- [x] T004 [P] Configure iOS settings: Info.plist notification keys, minimum deployment target iOS 15

---

## Phase 2: Foundation (Blocks All Stories)

**Purpose**: Loan model and database that all features depend on

- [x] T005 Implement `Loan` model with `fromMap()`/`toMap()`/`copyWith()` in `lib/models/loan.dart`
- [x] T006 Implement `BorrowerStats` value object in `lib/models/borrower_stats.dart`
- [x] T007 Implement `DatabaseService` in `lib/services/database_service.dart` — init DB, create table with indexes, all CRUD methods, `getStatsByBorrower()` query
- [x] T008 Write unit tests for Loan model in `test/models/loan_test.dart`
- [x] T009 Write unit tests for DatabaseService in `test/services/database_service_test.dart` (using sqflite_common_ffi)

**Checkpoint**: Database layer fully tested, all stories can begin

---

## Phase 3: User Story 1 — Record a Loan (P1) 🎯 MVP

**Goal**: User can create a loan with borrower name, amount, and due date

**Independent Test**: Add a loan → verify it's persisted and retrievable

- [x] T010 [US1] Implement `LoanFormScreen` in `lib/screens/loan_form_screen.dart` — form with borrowerName, amount, dueDate, notes fields + validation (name required, amount > 0, date required)
- [x] T011 [US1] Wire form save action to `DatabaseService.createLoan()` in `lib/main.dart` app setup
- [x] T012 [US1] Write widget test for form validation in `test/screens/loan_form_screen_test.dart`

**Checkpoint**: User can create and persist a loan

---

## Phase 4: User Story 2 — View Loan List (P1) 🎯 MVP

**Goal**: User sees all loans in a list sorted by due date with overdue highlighting

**Independent Test**: Create multiple loans → open app → see them listed correctly

- [x] T013 [US2] Implement `LoanCard` widget in `lib/widgets/loan_card.dart` — displays borrower, amount (THB formatted), due date, overdue indicator
- [x] T014 [US2] Implement `LoanListScreen` in `lib/screens/loan_list_screen.dart` — fetches loans from DB, displays in ListView, empty state, FAB to add
- [x] T015 [US2] Set `LoanListScreen` as home in `lib/main.dart`, wire navigation to `LoanFormScreen`
- [x] T016 [US2] Write widget test for LoanListScreen in `test/screens/loan_list_screen_test.dart`

**Checkpoint**: User can see all loans, navigate to add new ones

---

## Phase 5: User Story 3 — Due Date Notifications (P1) 🎯 MVP

**Goal**: App schedules iOS local notification at 9AM on each loan's due date

**Independent Test**: Create loan with future due date → verify notification is scheduled

- [x] T017 [US3] Implement `NotificationService` in `lib/services/notification_service.dart` — init plugin, requestPermissions, scheduleDueDateNotification (zonedSchedule at 9AM), cancelNotification
- [x] T018 [US3] Configure iOS notification setup in `ios/Runner/AppDelegate.swift`
- [x] T019 [US3] Integrate notification scheduling into loan create flow — schedule after save (skip if due date in past)
- [x] T020 [US3] Write unit test for NotificationService in `test/services/notification_service_test.dart` (mock plugin)

**Checkpoint**: Notifications scheduled on create, cancelled on delete

---

## Phase 6: User Story 4 — Mark Loan as Returned (P2)

**Goal**: User marks a loan as returned; notification cancelled, visual distinction in list

**Independent Test**: Mark active loan as returned → verify status change + notification cancelled

- [x] T021 [US4] Add "Mark as Returned" action to `LoanCard` (swipe action or button) in `lib/widgets/loan_card.dart`
- [x] T022 [US4] Wire mark-as-returned to `DatabaseService.markAsReturned()` + `NotificationService.cancelNotification()` in `lib/screens/loan_list_screen.dart`
- [x] T023 [US4] Style returned loans as visually distinct (opacity + strikethrough) in `lib/widgets/loan_card.dart`

**Checkpoint**: Loans can be marked returned, notifications cleaned up

---

## Phase 7: User Story 6 — Statistics by Borrower (P2)

**Goal**: A stats view showing total outstanding amount grouped by borrower, sorted descending

**Independent Test**: Create multiple loans for same borrower → stats screen shows summed total

- [x] T024 [US6] Implement `StatsScreen` in `lib/screens/stats_screen.dart` — calls `getStatsByBorrower()`, displays list with borrower name + total amount + loan count, empty state
- [x] T025 [US6] Add bottom navigation in `lib/main.dart` — tabs for Loans and Stats
- [x] T026 [US6] Write widget test for StatsScreen in `test/screens/stats_screen_test.dart`

**Checkpoint**: Stats view shows per-borrower totals for active loans

---

## Phase 8: User Story 5 — Edit/Delete Loan (P3)

**Goal**: User can edit loan details or delete a loan, with notification rescheduling

**Independent Test**: Edit due date → old notification cancelled, new one scheduled

- [x] T027 [US5] Add edit action — tap loan card navigates to `LoanFormScreen` pre-filled with loan data
- [x] T028 [US5] Implement update flow in `LoanFormScreen` — detect edit mode, call `updateLoan()`, reschedule notification if due date changed
- [x] T029 [US5] Add delete action with confirmation dialog to `LoanCard` — cancel notification then delete from DB
- [x] T030 [US5] Write widget test for edit/delete flows in `test/screens/loan_form_screen_test.dart`

**Checkpoint**: Full CRUD complete with notification sync

---

## Phase 9: Polish

**Purpose**: Cross-cutting improvements

- [x] T031 [P] Add empty state illustrations/messages to all screens
- [x] T032 [P] Format currency as THB with Thai locale (intl package) across all amount displays
- [x] T033 [P] Add error handling — DB init failure, notification permission denied graceful fallback
- [x] T034 Run `flutter analyze` and fix all lint warnings
- [x] T035 Run full test suite `flutter test` — all tests pass

---

## Dependencies & Execution Order

### Phase Dependencies

```
Phase 1 (Setup) → Phase 2 (Foundation) → Phases 3-8 (User Stories) → Phase 9 (Polish)
```

### User Story Dependencies

- **US1 (Record)**: Depends on Phase 2 only
- **US2 (View List)**: Depends on Phase 2 (needs loans to display, but can show empty state)
- **US3 (Notifications)**: Depends on Phase 2 (needs Loan model for scheduling)
- **US4 (Mark Returned)**: Depends on US2 (needs list screen) + US3 (needs notification cancel)
- **US5 (Edit/Delete)**: Depends on US1 (needs form) + US3 (needs notification reschedule)
- **US6 (Stats)**: Depends on Phase 2 only (uses getStatsByBorrower query)

### Parallel Opportunities

After Phase 2 completes:
- US1, US2, US3, US6 can all start in parallel (different files, independent features)
- US4 starts after US2 + US3
- US5 starts after US1 + US3

---

## Implementation Strategy

### MVP (P1 Stories Only)

1. Phase 1 → Phase 2 → Phase 3 + 4 + 5
2. **Validate**: Can create loans, see them listed, get notified on due date
3. This alone delivers the user's core request

### Full Delivery

4. Phase 6 + 7 (P2 stories: return + stats)
5. Phase 8 (P3: edit/delete)
6. Phase 9 (polish)

---

## Notes

- Commit after each completed task
- Run `flutter analyze` after each phase
- Use `sqflite_common_ffi` for database tests (avoids needing iOS simulator for unit tests)
- Normalize borrower names: trim whitespace, use case-insensitive GROUP BY in stats query
- iOS caps local notifications at 64 — acceptable for MVP scope
