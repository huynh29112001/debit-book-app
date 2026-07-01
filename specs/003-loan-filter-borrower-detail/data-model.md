# Data Model: Loans Filter & Borrower Loan History

**Date**: 2026-06-30 | **Storage**: sqflite (SQLite)

## Entity: Loan (unchanged)

No schema change, no migration. Existing `loans` table is reused. Relevant columns for this feature: `status` ('active' | 'returned'), `borrower_name`, `due_date`.

## Queries

### Loans list — Active (default)
```sql
SELECT * FROM loans WHERE status = 'active' ORDER BY due_date ASC;
```
(Existing `getLoans(status: 'active')`.)

### Loans list — All
```sql
SELECT * FROM loans ORDER BY due_date ASC;
```
(Existing `getLoans()`.)

### Borrower history (NEW)
```sql
SELECT * FROM loans
WHERE LOWER(borrower_name) = LOWER(?)
ORDER BY due_date ASC;
```
Returns all loans (active + returned) for the borrower, case-insensitive, earliest due date first.

## Display states (derived, not stored)

Per loan, the UI derives one of: active, due-today, overdue, returned — already implemented in `LoanCard`. Reused unchanged for both the list and the borrower history.

## Filter state (UI-only)

```dart
enum LoanFilter { active, all }
```
Held in `LoanListScreen` state; defaults to `active`. Not persisted.
