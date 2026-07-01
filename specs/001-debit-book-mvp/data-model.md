# Data Model: Debit Book MVP

**Date**: 2026-06-16 | **Storage**: sqflite (SQLite)

## Entity: Loan

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | INTEGER | PRIMARY KEY AUTOINCREMENT | Unique identifier |
| `borrower_name` | TEXT | NOT NULL | Person who owes money |
| `amount` | REAL | NOT NULL, CHECK(amount > 0) | Loan amount in THB |
| `due_date` | TEXT | NOT NULL | ISO 8601 date (YYYY-MM-DD) |
| `status` | TEXT | NOT NULL DEFAULT 'active' | 'active' or 'returned' |
| `notes` | TEXT | | Optional memo |
| `created_at` | TEXT | NOT NULL | ISO 8601 datetime |
| `returned_at` | TEXT | | ISO 8601 datetime, set when marked returned |

## SQL Schema

```sql
CREATE TABLE IF NOT EXISTS loans (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  borrower_name TEXT NOT NULL,
  amount REAL NOT NULL CHECK(amount > 0),
  due_date TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'active',
  notes TEXT,
  created_at TEXT NOT NULL,
  returned_at TEXT
);

CREATE INDEX idx_loans_status ON loans(status);
CREATE INDEX idx_loans_borrower ON loans(borrower_name);
CREATE INDEX idx_loans_due_date ON loans(due_date);
```

## Key Queries

### List active loans (sorted by due date)
```sql
SELECT * FROM loans WHERE status = 'active' ORDER BY due_date ASC;
```

### Statistics: total by borrower
```sql
SELECT borrower_name, SUM(amount) as total_amount, COUNT(*) as loan_count
FROM loans
WHERE status = 'active'
GROUP BY borrower_name
ORDER BY total_amount DESC;
```

### Mark as returned
```sql
UPDATE loans SET status = 'returned', returned_at = ? WHERE id = ?;
```

## Dart Model

```dart
class Loan {
  final int? id;
  final String borrowerName;
  final double amount;
  final DateTime dueDate;
  final String status; // 'active' | 'returned'
  final String? notes;
  final DateTime createdAt;
  final DateTime? returnedAt;
}
```

## Design Decisions

- **Dates as ISO 8601 TEXT**: SQLite has no native date type; TEXT with ISO format allows easy sorting and comparison.
- **Status as TEXT**: Only 2 values for MVP. Keeps schema simple vs. a boolean `is_returned`.
- **No separate borrower table**: Borrower is just a name string. No need for a contacts system in MVP.
- **Notification ID = Loan ID**: Use the loan's integer ID as the notification identifier for easy cancel/reschedule.
