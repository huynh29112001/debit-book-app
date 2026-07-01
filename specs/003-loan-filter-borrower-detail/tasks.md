# Tasks: Loans Filter & Borrower Loan History

**Input**: Design docs in `specs/003-loan-filter-borrower-detail/`
**Tests**: Included (Constitution IV).
**Project root**: `debit_book/`

## Phase 1: Setup
- [X] T001 Confirm baseline green: `flutter analyze` + `flutter test` in `debit_book/`

## Phase 2: Foundational (data layer)
- [X] T002 Add `getLoansByBorrower(String borrowerName)` (case-insensitive, `ORDER BY due_date ASC`) in `debit_book/lib/services/database_service.dart`
- [X] T003 [P] Add `getLoansByBorrower` tests (returns active+returned, chronological, case-insensitive) in `debit_book/test/services/database_service_test.dart`

## Phase 3: User Story 1 + 2 - Loans default-active + Active/All filter (P1)
- [X] T004 [US1][US2] Add `LoanFilter { active, all }` state (default active) and a `SegmentedButton` control; load active→`getLoans(status:'active')`, all→`getLoans()` in `debit_book/lib/screens/loan_list_screen.dart`
- [X] T005 [US1] Filter-appropriate empty states (active-empty vs all-empty) in `debit_book/lib/screens/loan_list_screen.dart`
- [X] T006 [P][US1][US2] Update/add widget tests: default hides returned, All shows returned, toggle back hides, empty-state text in `debit_book/test/screens/loan_list_screen_test.dart`

## Phase 4: User Story 3 - Borrower loan history (P2)
- [X] T007 [US3] Hide `LoanCard` trailing actions menu when both `onMarkReturned` and `onDelete` are null in `debit_book/lib/widgets/loan_card.dart`
- [X] T008 [US3] Create read-only `BorrowerLoansScreen(databaseService, borrowerName)` listing `getLoansByBorrower` results in `debit_book/lib/screens/borrower_loans_screen.dart`
- [X] T009 [US3] Make Statistics borrower rows tappable (chevron) → navigate to `BorrowerLoansScreen` in `debit_book/lib/screens/stats_screen.dart`
- [X] T010 [P][US3] Widget tests: borrower history lists all (incl returned), chronological, read-only (no menu) in `debit_book/test/screens/borrower_loans_screen_test.dart`
- [X] T011 [P][US3] Stats tap-navigation widget test in `debit_book/test/screens/stats_screen_test.dart`

## Phase 5: Polish
- [X] T012 `flutter analyze` clean + full `flutter test` green in `debit_book/`

## Dependencies
- T002 blocks T003, T008.
- T004 blocks T005, T006.
- T007 before T008/T010 (read-only card).
- US1/US2 (Phase 3) and US3 (Phase 4) are otherwise independent.

## MVP
US1 + US2 (default active list + filter) is the MVP; US3 (borrower history) is the value-add drill-down.
