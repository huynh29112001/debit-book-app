# Research: Loans Filter & Borrower Loan History

**Date**: 2026-06-30

## Decision 1: Filter control UI

**Decision**: Use a Material 3 `SegmentedButton<LoanFilter>` with two segments — Active (default) and All — placed at the top of the Loans list.

**Rationale**: Clear, single-tap, shows the current selection, friendly and consistent with Material 3 already in use. No extra dependency.

**Alternatives rejected**: PopupMenu (hides current state), tabs (heavier; implies separate pages), FilterChips (two-chip multi-select semantics are less obvious for a mutually-exclusive choice).

## Decision 2: Default filter = active

**Decision**: List state holds a `LoanFilter` enum defaulting to `active`. `active` → `getLoans(status: 'active')`; `all` → `getLoans()` (no status filter, existing behavior).

**Rationale**: Reuses the existing `getLoans({status})` API; minimal change. Active already includes overdue/due-today (date-derived, status still `active`).

## Decision 3: Borrower history query

**Decision**: Add `getLoansByBorrower(String borrowerName)` returning all loans where `LOWER(borrower_name) = LOWER(?)`, ordered by `due_date ASC`.

**Rationale**: Case-insensitive match mirrors the existing stats grouping (`GROUP BY LOWER(borrower_name)`), so tapping a grouped row returns exactly that group's loans. Chronological by due date matches "past until now".

**Alternatives rejected**: Exact-case match — would split "John"/"john" inconsistently with stats grouping.

## Decision 4: Read-only history presentation

**Decision**: Reuse `LoanCard` without action callbacks; make `LoanCard` hide its trailing actions menu when both `onMarkReturned` and `onDelete` are null.

**Rationale**: Consistent visuals (state badges, strikethrough for returned) with zero duplication; read-only context shouldn't offer edit/delete actions. Existing list still passes callbacks, so its menu is unchanged.

## No new dependencies, no schema migration.
