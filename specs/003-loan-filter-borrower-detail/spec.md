# Feature Specification: Loans Filter & Borrower Loan History

**Feature Branch**: `003-loan-filter-borrower-detail`

**Created**: 2026-06-30

**Status**: Draft

**Input**: User description: "by default, i want to Loans page just display loans that not returned, but i can more filter to get all loans. and in stats tab, i can touch to a person then list all loans from the past until now"

## Summary

Two focused improvements to make the loan list less cluttered and the statistics more explorable:
1. The Loans page defaults to showing only loans that are **not yet returned** (active), with an easy filter to switch to **all** loans (including returned ones).
2. In the Statistics tab, tapping a borrower opens that person's **full loan history** — every loan to them, past to present, including returned loans.

No changes to how loans are recorded or to reminders. This is about viewing and filtering existing data.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Loans Page Defaults to Active Loans (Priority: P1)

As a lender, I want the Loans page to show only loans that haven't been returned yet by default, so my list stays focused on what's still owed.

**Why this priority**: This is the primary requested behavior and reduces clutter for the main daily view.

**Independent Test**: With a mix of active and returned loans, open the Loans page and verify only non-returned loans appear by default.

**Acceptance Scenarios**:

1. **Given** I have active and returned loans, **When** I open the Loans page, **Then** only non-returned (active, including overdue and due-today) loans are listed.
2. **Given** all of my loans are returned, **When** I open the Loans page in its default view, **Then** I see a friendly empty state indicating there are no active loans.
3. **Given** I am viewing the default (active) list, **When** I mark a loan as returned, **Then** it disappears from the default list.

---

### User Story 2 - Filter to View All Loans (Priority: P1)

As a lender, I want to switch the Loans page filter to show all loans, including returned ones, so I can review my complete record when needed.

**Why this priority**: The user explicitly wants the ability to see everything; it's the counterpart to the default view.

**Independent Test**: Toggle the filter to "All" and verify both active and returned loans appear; toggle back to "Active" and verify returned loans are hidden again.

**Acceptance Scenarios**:

1. **Given** I have active and returned loans, **When** I switch the filter to "All", **Then** both active and returned loans are listed.
2. **Given** the filter is set to "All", **When** I switch back to "Active", **Then** returned loans are hidden again.
3. **Given** the filter control is visible, **When** I look at it, **Then** the currently selected filter is clearly indicated.

---

### User Story 3 - Borrower Loan History from Statistics (Priority: P2)

As a lender, I want to tap a person in the Statistics tab and see all loans I've ever given them, past to present, so I can review our full history including settled loans.

**Why this priority**: Adds valuable drill-down to statistics, but builds on the existing stats view.

**Independent Test**: Create several loans (some returned) for one borrower, tap that borrower in Statistics, and verify every loan to them is listed in chronological order.

**Acceptance Scenarios**:

1. **Given** a borrower has multiple loans (some active, some returned), **When** I tap that borrower in Statistics, **Then** I see a screen listing all of their loans, including returned ones.
2. **Given** the borrower history screen is open, **When** I view the list, **Then** loans are ordered chronologically (earliest due date to latest).
3. **Given** the borrower history screen, **When** I view each loan, **Then** its state (active, due today, overdue, returned) and amount and date are clearly shown.
4. **Given** the borrower history screen, **When** I navigate back, **Then** I return to the Statistics tab unchanged.

---

### Edge Cases

- Borrower names that differ only by letter case (e.g., "John" / "john") are treated as the same person, consistent with how Statistics already groups them.
- A borrower with only returned loans still appears reachable via history if surfaced; the default Statistics list (active only) may not show them — history is reached by tapping a listed borrower.
- Empty default Loans view (everything returned) shows a friendly empty state distinct from the "no loans at all" state.
- Switching filters must not lose or alter any data; it only changes what is displayed.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The Loans page MUST default to displaying only loans whose status is not "returned".
- **FR-002**: The Loans page MUST provide a clearly labeled filter to switch between "Active" (default) and "All" loans, with the active selection visibly indicated.
- **FR-003**: When the filter is "All", the Loans page MUST display both active and returned loans.
- **FR-004**: Changing the filter MUST update the displayed list immediately and MUST NOT modify any stored data.
- **FR-005**: The Loans page MUST show a friendly, filter-appropriate empty state (e.g., "no active loans" vs. "no loans yet").
- **FR-006**: The Statistics tab MUST allow tapping a borrower to open that borrower's full loan history.
- **FR-007**: The borrower history view MUST list all loans for that borrower (case-insensitive name match), including returned loans, ordered chronologically by due date (earliest first).
- **FR-008**: The borrower history view MUST clearly convey each loan's state, amount, and due date.
- **FR-009**: These changes MUST NOT alter loan creation, editing, deletion, reminder behavior, or statistics totals (which remain active-only).

### Key Entities

- **Loan**: Unchanged. Filtered/queried by `status` and by borrower name (case-insensitive).
- **Borrower view**: A derived, read-only grouping of loans by borrower name; not persisted.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: By default, 0 returned loans appear on the Loans page; 100% of non-returned loans appear.
- **SC-002**: Switching to "All" shows 100% of loans (active + returned); switching back hides 100% of returned loans.
- **SC-003**: Tapping any borrower in Statistics opens a history listing 100% of that borrower's loans (active + returned) in chronological order.
- **SC-004**: No regression: loan totals in Statistics remain active-only, and create/edit/delete/return/reminders behave exactly as before.

## Assumptions

- "Not returned" means loan status is `active` (which includes overdue and due-today loans). Only `returned` loans are excluded by default.
- The filter has exactly two options for now: Active (default) and All. No date-range or per-borrower filtering on the Loans page in this feature.
- Chronological order uses due date ascending (earliest to latest).
- The borrower history view is read-only display reusing existing loan presentation; editing/deleting from it is out of scope for this feature.
- Statistics totals continue to count active loans only (unchanged).
