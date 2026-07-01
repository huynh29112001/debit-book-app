# Data Model: Cross-Platform Support

**Date**: 2026-06-29 | **Storage**: sqflite (SQLite)

## Entity: Loan (unchanged)

The `loans` schema from spec 001 is reused with **no migration**. It is already platform-agnostic and works identically on iOS and Android via sqflite.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | INTEGER | PRIMARY KEY AUTOINCREMENT | Unique identifier (also used as notification ID) |
| `borrower_name` | TEXT | NOT NULL | Person who owes money |
| `amount` | REAL | NOT NULL, CHECK(amount > 0) | Loan amount in THB |
| `due_date` | TEXT | NOT NULL | ISO 8601 date |
| `status` | TEXT | NOT NULL DEFAULT 'active' | 'active' or 'returned' |
| `notes` | TEXT | | Optional memo |
| `created_at` | TEXT | NOT NULL | ISO 8601 datetime |
| `returned_at` | TEXT | | Set when marked returned |

No schema changes are required for this feature. Cross-platform support is a platform-config + UX concern, not a data concern.

## Concept: Reminder (behavioral model, not persisted)

A Reminder is a scheduled local notification derived from a Loan. It is not a DB row; it is managed by the OS scheduler keyed on `loan.id`.

### State / lifecycle

| Trigger | Action | iOS | Android |
|---------|--------|-----|---------|
| Create active loan, due date ≥ today | schedule at 09:00 due date | `zonedSchedule` | `zonedSchedule`, exact → inexact fallback |
| Create loan, due date in past | no schedule | n/a | n/a |
| Edit due date | cancel + reschedule | same | same |
| Mark returned | cancel | same | same |
| Delete | cancel | same | same |
| Device reboot | persists automatically | OS-native | requires boot receiver + RECEIVE_BOOT_COMPLETED |
| Exact alarm denied/restricted | n/a | fall back to inexact (same-day) |

### Scheduling-mode decision (Android)

```
try schedule with exactAllowWhileIdle
  └─ on permission/exception → reschedule with inexactAllowWhileIdle
```

Reminder always fires on the correct **day**; only minute-level precision degrades under restriction (FR-006).

## Validation Rules (enforced in UI + model)

- `borrower_name`: required, non-empty after trim.
- `amount`: required, parses to a number > 0.
- `due_date`: required.
- These map to friendly field-level messages (FR-010).

## Notes

- Notification ID = Loan ID (integer) — enables deterministic cancel/reschedule, unchanged from MVP.
- No borrower entity, no accounts, no sync — offline-first retained.
