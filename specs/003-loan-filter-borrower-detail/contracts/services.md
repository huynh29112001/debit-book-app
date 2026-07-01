# Service Contracts: Loans Filter & Borrower Loan History

**Date**: 2026-06-30

## DatabaseService (delta)

Existing methods unchanged. One method added:

```dart
/// All loans for a borrower (case-insensitive name match), active + returned,
/// ordered by due_date ascending (earliest first).
Future<List<Loan>> getLoansByBorrower(String borrowerName);
```

`getLoans({String? status})` is reused as-is for the list filter:
- Active filter → `getLoans(status: 'active')`
- All filter → `getLoans()`

## UI Contracts

### LoanListScreen
- Holds `LoanFilter` (default `active`).
- Renders a `SegmentedButton` (Active | All) above the list; selection visibly indicated.
- Reloads the list on filter change; no data mutation.
- Empty states: active-empty vs all-empty messaging.

### LoanCard (delta)
- When both `onMarkReturned` and `onDelete` are null, the trailing actions menu is hidden (read-only mode). Otherwise unchanged.

### StatsScreen (delta)
- Each borrower row is tappable (with a trailing chevron affordance) and navigates to `BorrowerLoansScreen` for that borrower.

### BorrowerLoansScreen (new)
- Inputs: `DatabaseService`, `borrowerName`.
- Loads `getLoansByBorrower(borrowerName)`; lists read-only `LoanCard`s (no action menu).
- AppBar title shows the borrower name.
- Friendly empty state if none (defensive; normally reached only for borrowers that have loans).
