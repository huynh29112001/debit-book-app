# Feature Specification: Cross-Platform Support (iOS + Android) with Friendly UI

**Feature Branch**: `002-cross-platform-support`

**Created**: 2026-06-29

**Status**: Draft

**Input**: User description: "i want to build both ios and android app. currently just have full feature of ios, please review previous requirement then verify all missing feature of both ios and android app. please keep UI as friendly with user"

## Summary

The Debit Book app currently delivers its full feature set (record loan, view list, due-date reminders, mark returned, edit/delete, statistics) on iOS. This feature extends the app so the **same complete experience runs on Android** with full feature parity, while making the **user interface friendly, clear, and consistent** on both platforms. The work is primarily about closing platform gaps (especially reliable reminders on Android) and polishing the user experience — not adding new business capabilities.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Use Every Existing Feature on Android (Priority: P1)

As an Android user, I want to record loans, view my loan list, mark loans as returned, edit or delete them, and see statistics exactly like an iOS user, so that the app is equally useful on my phone.

**Why this priority**: Feature parity is the core of this request. Without it, Android users get a degraded or broken product.

**Independent Test**: Install on an Android device, then create a loan, view it in the list, edit it, mark it returned, delete a loan, and open the statistics view — verifying each behaves identically to iOS.

**Acceptance Scenarios**:

1. **Given** the app is installed on Android, **When** I add a loan with borrower name, amount, and due date, **Then** it is saved locally and appears in my loan list.
2. **Given** I have loans on Android, **When** I edit, mark as returned, or delete a loan, **Then** the change persists across app restarts just as on iOS.
3. **Given** I have multiple loans on Android, **When** I open the statistics view, **Then** totals are grouped by borrower and sorted by amount descending, counting only active loans.
4. **Given** the same loan data, **When** I compare the Android and iOS screens, **Then** the available actions and information shown are equivalent.

---

### User Story 2 - Reliable Due-Date Reminders on Android (Priority: P1)

As an Android user, I want to receive a reminder notification on the day a loan is due — even after restarting my phone — so that I don't forget to ask for repayment.

**Why this priority**: Reminders are the app's key differentiator. On Android, scheduled local notifications require explicit permissions and reboot persistence that are easy to miss; without them, the headline feature silently fails.

**Independent Test**: On an Android device, create a loan due today, confirm the permission prompt appears and can be granted, restart the device, and verify the reminder still fires at the scheduled time.

**Acceptance Scenarios**:

1. **Given** I am creating my first loan on Android 13+, **When** the app needs to send reminders, **Then** I am asked to grant notification permission with a clear explanation.
2. **Given** a loan with a due date of today exists, **When** the scheduled reminder time arrives, **Then** I receive a notification naming the borrower and amount.
3. **Given** a scheduled reminder exists, **When** I restart my Android device before the due date, **Then** the reminder still fires at the correct time.
4. **Given** I mark a loan returned or delete it on Android, **When** the original due date arrives, **Then** no reminder is sent.
5. **Given** the device restricts exact-time alarms, **When** a reminder is scheduled, **Then** the reminder still fires on the correct day (timing may be approximate) rather than not firing at all.

---

### User Story 3 - Maintain Full iOS Behavior (Priority: P1)

As an existing iOS user, I want all current features and reminders to keep working unchanged after the app becomes cross-platform, so that the upgrade does not regress my experience.

**Why this priority**: Extending to Android must not break the platform that already works.

**Independent Test**: Run the existing iOS test suite and manual flows after the cross-platform changes and confirm no regressions in CRUD, reminders, or statistics.

**Acceptance Scenarios**:

1. **Given** the app runs on iOS after this change, **When** I perform any existing action (add/view/edit/return/delete/stats), **Then** behavior is identical to before.
2. **Given** an iOS loan with a due date, **When** the reminder time arrives, **Then** the notification fires as it did previously.

---

### User Story 4 - Friendly, Consistent User Interface (Priority: P2)

As a user on either platform, I want a clean, easy-to-understand interface with helpful guidance, so that I can use the app confidently without instructions.

**Why this priority**: The user explicitly asked to keep the UI friendly. A polished, forgiving UI increases task success and reduces mistakes, but it builds on top of the parity work.

**Independent Test**: Walk through first launch, empty states, adding a loan, an invalid input, and a destructive action on both platforms, verifying clear guidance, confirmations, and consistent visual language.

**Acceptance Scenarios**:

1. **Given** I open the app with no loans, **When** the list screen appears, **Then** I see a friendly empty-state message that guides me to add my first loan.
2. **Given** I enter invalid input (empty name, empty or non-positive amount), **When** I try to save, **Then** I see a clear, specific, friendly error message next to the relevant field.
3. **Given** I choose to delete a loan, **When** I confirm, **Then** I am first shown a confirmation prompt to prevent accidental loss, with an option to cancel.
4. **Given** I view the loan list, **When** loans are overdue, due today, or returned, **Then** each state is visually distinct and easy to tell apart at a glance (color, label, or icon).
5. **Given** I perform an action like marking returned or deleting, **When** the action completes, **Then** I receive lightweight feedback confirming what happened (e.g., a brief confirmation message with optional undo where reasonable).
6. **Given** I use the app on either platform, **When** I navigate between screens, **Then** layout, typography, spacing, currency, and date formatting are consistent and readable.

---

### Edge Cases

- **Notification permission denied (either platform)**: The app must keep working for all non-reminder features and show a non-blocking explanation of how to enable reminders later.
- **Exact-alarm permission unavailable/denied on Android**: Reminders fall back to approximate timing on the correct day rather than failing silently.
- **Device rebooted before due date**: Scheduled reminders must persist and still fire (requires boot-persistence handling on Android; native on iOS).
- **Due date already in the past at creation**: Loan is saved, but no reminder is scheduled.
- **Long borrower names / large amounts / special characters**: UI must truncate or wrap gracefully without breaking layout; amount validated as a positive number.
- **Dark mode / system theme**: UI remains legible and friendly in both light and dark system themes on both platforms.
- **Different screen sizes and densities**: Layout adapts without clipping or overlap across common phone sizes.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The app MUST run on both iOS and Android from a single shared codebase, with feature parity across all existing capabilities (create, view, edit, delete, mark returned, statistics, reminders).
- **FR-002**: All existing loan data MUST persist locally on-device on Android, equivalent to the existing iOS behavior, with no backend or network dependency.
- **FR-003**: The app MUST schedule a due-date reminder for each active loan on both platforms.
- **FR-004**: On Android, the app MUST request notification permission (where the OS version requires it) with a clear, user-friendly rationale before relying on reminders.
- **FR-005**: On Android, scheduled reminders MUST persist across device reboots and still fire at the correct time.
- **FR-006**: When the platform restricts exact-time alarms, reminders MUST still fire on the correct day using approximate timing rather than failing.
- **FR-007**: The app MUST cancel scheduled reminders when a loan is marked returned or deleted, on both platforms.
- **FR-008**: The app MUST continue to function for all non-reminder features when notification permission is denied, and MUST communicate how to enable reminders later.
- **FR-009**: The app MUST present a friendly empty state on the loan list and statistics screens when there is no data, guiding the user to the next action.
- **FR-010**: The app MUST validate inputs (borrower name required, amount required and positive, due date required) and show clear, field-specific, friendly error messages.
- **FR-011**: The app MUST require an explicit confirmation before destructive actions (delete), with the ability to cancel.
- **FR-012**: The app MUST visually distinguish loan states — active, due today, overdue, and returned — in an easily scannable way.
- **FR-013**: The app MUST provide lightweight feedback after key actions (save, mark returned, delete) confirming the result to the user.
- **FR-014**: The UI MUST remain consistent and legible across both platforms and across light and dark system themes, common phone sizes, and the default currency/date formatting (THB, Thai locale defaults).
- **FR-015**: The change MUST NOT regress any existing iOS feature or reminder behavior.
- **FR-016**: Project governance documents (constitution and platform assumptions) MUST be updated to reflect that the supported targets are now both iOS and Android.

### Key Entities

- **Loan**: Money lent to someone. Attributes: id, borrower name, amount, currency (default THB), due date, status (active/returned), notes, created date. Unchanged from MVP; must behave identically on both platforms.
- **Reminder**: A scheduled local notification tied to a loan's due date. Must be cancellable, reboot-persistent, and degrade to approximate timing when exact alarms are restricted.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of features available on iOS are available and behave equivalently on Android.
- **SC-002**: A loan reminder created on Android fires on the correct day in 100% of tested cases, including after a device reboot.
- **SC-003**: Existing iOS automated tests and core manual flows pass with zero regressions after the change.
- **SC-004**: A first-time user can record their first loan within 60 seconds on either platform without external instructions.
- **SC-005**: No destructive action (delete) can be completed without a confirmation step, measured across all delete entry points.
- **SC-006**: The app remains fully usable (all non-reminder features) when notification permission is denied, on both platforms.
- **SC-007**: Loan state (active, due today, overdue, returned) is correctly and distinctly conveyed in 100% of list rows under both light and dark themes.

## Assumptions

- The existing single Flutter codebase is reused; no separate native rewrite per platform.
- Minimum supported Android version is Android 8.0 (API 26) or higher, to support notification channels and scheduled alarms; minimum iOS remains iOS 15+.
- Storage remains local-only (offline-first); no cloud sync, accounts, or backend is introduced.
- Currency defaults to THB and reminder time defaults to 9:00 AM on the due date, consistent with the MVP.
- "Friendly UI" means clarity, helpful empty/error states, confirmations, consistent visual language, and theme/size adaptiveness — not a full visual redesign or new branding.
- Single user per device; no multi-user, sharing, or sign-in features are added.
- This feature focuses on platform parity and UX polish; no new loan-management business features are introduced.
