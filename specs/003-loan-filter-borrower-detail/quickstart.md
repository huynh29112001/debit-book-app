# Quickstart: Loans Filter & Borrower Loan History

**Date**: 2026-06-30 | **Project root**: `debit_book/`

## Setup & checks
```bash
cd debit_book
flutter pub get
flutter analyze
flutter test
```

## Validation Scenarios

### A. Default active filter (US1)
1. Create 2 active loans and 1 loan, then mark one returned.
2. Open Loans tab → only the active (non-returned) loans show; the returned one is hidden.
3. Mark another loan returned → it disappears from the default list.
**Pass**: default shows active only.

### B. Filter to All (US2)
1. On Loans tab, switch the filter to **All** → returned loans now also appear.
2. Switch back to **Active** → returned loans hidden again; current selection is clearly indicated.
**Pass**: toggle works both ways, no data changes.

### C. Borrower history from Stats (US3)
1. Create several loans for one borrower (e.g., "John"), mark some returned.
2. Stats tab → tap "John" → history screen lists ALL John's loans (active + returned), earliest due date first, each showing state/amount/date.
3. Back → returns to Stats unchanged.
**Pass**: full chronological history shown.

### D. No-regression
- Statistics totals still count active loans only.
- Create/edit/delete/return and reminders behave as before.

## References
- Contracts: `contracts/services.md`
- Data model: `data-model.md`
