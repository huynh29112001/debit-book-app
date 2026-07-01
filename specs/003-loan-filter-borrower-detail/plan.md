# Implementation Plan: Loans Filter & Borrower Loan History

**Branch**: `003-loan-filter-borrower-detail` | **Date**: 2026-06-30 | **Spec**: `specs/003-loan-filter-borrower-detail/spec.md`

## Summary

Two view-layer features on the existing cross-platform Flutter app: (1) the Loans list defaults to active (non-returned) loans with an Active/All filter control; (2) tapping a borrower in Statistics opens a read-only history of all that borrower's loans (active + returned), chronological by due date. The only data-layer addition is a `getLoansByBorrower(name)` query. No schema change, no new dependencies.

## Technical Context

**Language/Version**: Dart 3.x (Flutter ≥3.22)
**Primary Dependencies**: existing (sqflite, intl) — no new packages
**Storage**: SQLite via sqflite — existing `loans` table, no migration
**Testing**: `flutter test` (unit + widget)
**Target Platform**: iOS 15+ and Android 8.0+ (API 26+)
**Project Type**: Mobile app (single shared Flutter codebase)
**Constraints**: Offline-only, no regression to existing behavior, statistics totals remain active-only

## Constitution Check

| Principle | Status | Notes |
|-----------|--------|-------|
| I. Offline-First | ✅ Pass | Local SQLite query only |
| II. Simplicity | ✅ Pass | One new query, one new screen, a filter toggle; no new deps or state framework |
| III. Cross-Platform | ✅ Pass | Pure Flutter UI/data; identical on both platforms |
| IV. Test Coverage | ✅ Plan | DB query test + widget tests for filter and borrower history |
| V. Single Responsibility | ✅ Pass | New `BorrowerLoansScreen`; query added to existing `DatabaseService` |

No violations.

## Project Structure

```text
debit_book/
├── lib/
│   ├── services/database_service.dart      # ADD: getLoansByBorrower(name)
│   ├── screens/
│   │   ├── loan_list_screen.dart           # MODIFY: default active + Active/All filter
│   │   ├── stats_screen.dart               # MODIFY: tappable borrower row -> history
│   │   └── borrower_loans_screen.dart      # NEW: borrower history (read-only)
│   └── widgets/loan_card.dart              # MODIFY: hide actions menu when read-only
└── test/
    ├── services/database_service_test.dart # ADD: getLoansByBorrower tests
    └── screens/
        ├── loan_list_screen_test.dart      # MODIFY/ADD: filter behavior + empty states
        ├── stats_screen_test.dart          # ADD: borrower tap navigation
        └── borrower_loans_screen_test.dart # NEW: history list + ordering + states
```

**Structure Decision**: Reuse the existing flat layout. Add one screen and one query. Reuse `LoanCard` for the history list (made read-only) to keep presentation consistent.

## Complexity Tracking

No constitution violations; nothing to justify.
