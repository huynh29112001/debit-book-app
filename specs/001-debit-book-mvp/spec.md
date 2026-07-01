# Feature Specification: Debit Book MVP

**Feature Branch**: `001-debit-book-mvp`

**Created**: 2026-06-15

**Status**: Draft

**Input**: User description: "i want to build a ios app code by flutter about a debit app (that store a loan to people). and have noti in day must return to me"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Record a Loan (Priority: P1)

As a lender, I want to record when I lend money to someone so that I can keep track of all my outstanding debts.

**Why this priority**: This is the core functionality — without recording loans, the app has no purpose.

**Independent Test**: Can be fully tested by creating a new loan entry with borrower name, amount, and due date, then verifying it appears in the loan list.

**Acceptance Scenarios**:

1. **Given** the app is open, **When** I tap "Add Loan" and enter borrower name "John", amount "500", and due date "2026-07-01", **Then** the loan is saved and appears in my loan list.
2. **Given** I am adding a loan, **When** I leave the amount empty and tap save, **Then** the app shows a validation error and does not save.
3. **Given** I am adding a loan, **When** I leave the borrower name empty and tap save, **Then** the app shows a validation error and does not save.

---

### User Story 2 - View Loan List (Priority: P1)

As a lender, I want to see all my outstanding loans in one place so that I know who owes me money and when it's due.

**Why this priority**: Viewing loans is essential to make the recorded data useful.

**Independent Test**: Can be tested by adding multiple loans and verifying they all appear in the list with correct details (borrower, amount, due date, status).

**Acceptance Scenarios**:

1. **Given** I have 3 recorded loans, **When** I open the app, **Then** I see all 3 loans with borrower name, amount, and due date displayed.
2. **Given** I have loans with different due dates, **When** I view the list, **Then** overdue loans are visually distinguished (e.g., red highlight or label).
3. **Given** I have no loans, **When** I open the app, **Then** I see an empty state message prompting me to add my first loan.

---

### User Story 3 - Due Date Notification Reminders (Priority: P1)

As a lender, I want to receive a notification on the day a loan is due so that I can remind the borrower to repay.

**Why this priority**: This is a key differentiator — the user explicitly requested notifications on due dates.

**Independent Test**: Can be tested by creating a loan with today's date as due date and verifying a local notification is triggered.

**Acceptance Scenarios**:

1. **Given** a loan with due date of today exists, **When** the scheduled notification time arrives (e.g., 9:00 AM), **Then** I receive a push notification saying "[Borrower] owes you [Amount] — due today".
2. **Given** a loan with a future due date, **When** I save the loan, **Then** a local notification is scheduled for that due date.
3. **Given** a loan is marked as returned, **When** the due date arrives, **Then** no notification is sent.

---

### User Story 4 - Mark Loan as Returned (Priority: P2)

As a lender, I want to mark a loan as returned when the borrower pays me back so that I can track which debts are settled.

**Why this priority**: Closing the loop on loans is important but secondary to recording and being reminded.

**Independent Test**: Can be tested by marking an existing loan as returned and verifying it moves to a "returned" state and no longer triggers notifications.

**Acceptance Scenarios**:

1. **Given** an active loan exists, **When** I tap "Mark as Returned", **Then** the loan status changes to "Returned" and the scheduled notification is cancelled.
2. **Given** a loan is marked as returned, **When** I view the loan list, **Then** the returned loan is visually distinct (e.g., strikethrough or moved to a separate section).

---

### User Story 5 - Edit/Delete a Loan (Priority: P3)

As a lender, I want to edit or delete a loan entry in case I made a mistake when recording it.

**Why this priority**: Error correction is useful but not core to the main flow.

**Independent Test**: Can be tested by editing an existing loan's amount or due date and verifying the change is persisted and notifications are rescheduled.

**Acceptance Scenarios**:

1. **Given** an active loan exists, **When** I edit the due date, **Then** the old notification is cancelled and a new one is scheduled for the updated date.
2. **Given** an active loan exists, **When** I delete it, **Then** it is removed from the list and its notification is cancelled.
3. **Given** I am editing a loan, **When** I confirm the edit, **Then** the updated details appear in the loan list.

---

### User Story 6 - Statistics by Borrower (Priority: P2)

As a lender, I want to see a statistics view showing the total loan amount grouped by borrower name so that I can quickly see who owes me the most overall.

**Why this priority**: Gives the user an at-a-glance summary — valuable once multiple loans exist but not needed for basic operation.

**Independent Test**: Can be tested by creating multiple loans for the same borrower and verifying the statistics view aggregates totals correctly.

**Acceptance Scenarios**:

1. **Given** I have loans of 500 and 300 to "John" and 200 to "Jane", **When** I navigate to the statistics view, **Then** I see "John: 800 THB" and "Jane: 200 THB".
2. **Given** I have loans with some marked as returned, **When** I view statistics, **Then** only active (unreturned) loans are counted in the totals.
3. **Given** I have no active loans, **When** I view statistics, **Then** I see an empty state or a "No outstanding loans" message.
4. **Given** the statistics view is displayed, **When** I look at the list, **Then** borrowers are sorted by total amount descending (highest debt first).

---

### Edge Cases

- What happens when the user denies notification permissions? → Show a prompt explaining why notifications are needed, and allow the app to function without them (notifications just won't fire).
- What happens when a loan has a due date in the past at creation time? → Allow it (user may be recording existing debts) but skip notification scheduling.
- What happens if the device is off/restarted on the due date? → iOS local notifications persist through reboots; they will still fire.
- What happens with very large amounts or special characters in names? → Validate amount is a positive number; allow any text for borrower name.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST allow users to create a loan entry with: borrower name (required), amount (required, positive number), due date (required), and optional notes.
- **FR-002**: System MUST persist all loan data locally on device (offline-first).
- **FR-003**: System MUST display all loans in a scrollable list, sorted by due date (nearest first).
- **FR-004**: System MUST visually distinguish overdue loans from active and returned loans.
- **FR-005**: System MUST schedule a local notification for each active loan on its due date.
- **FR-006**: System MUST cancel scheduled notifications when a loan is marked as returned or deleted.
- **FR-007**: System MUST allow users to mark a loan as "Returned".
- **FR-008**: System MUST allow users to edit and delete loan entries.
- **FR-009**: System MUST request notification permissions from the user on first loan creation.
- **FR-010**: System MUST work entirely offline with local storage (no backend/server required for MVP).
- **FR-011**: System MUST provide a statistics view showing total outstanding loan amount grouped by borrower name, sorted by amount descending, counting only active loans.

### Key Entities

- **Loan**: Represents money lent to someone. Attributes: id, borrower name, amount, currency (default THB), due date, status (active/returned), notes, created date.
- **Notification**: A scheduled local notification tied to a loan's due date. Cancelled when loan is returned/deleted.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: User can create, view, edit, and delete loans within the app in under 10 seconds per action.
- **SC-002**: Local notifications fire correctly on the due date for all active loans.
- **SC-003**: App launches and displays loan list in under 2 seconds on a standard iOS device.
- **SC-004**: All data persists across app restarts without loss.
- **SC-005**: App runs fully offline without any network connectivity.

## Assumptions

- Target platform is iOS only (Flutter single-platform build for MVP).
- Local storage only — no cloud sync, no user accounts, no backend server.
- Currency defaults to THB (Thai Baht) with no multi-currency support in MVP.
- Single user per device (no multi-user/sharing features).
- Notification time defaults to 9:00 AM on the due date.
- Flutter is the development framework (Dart language).
- Minimum iOS deployment target: iOS 15+.
- State management and architecture kept simple (no complex patterns for MVP).
