# Service Contracts: Debit Book MVP

**Date**: 2026-06-16

## LoanService

The primary service handling all loan CRUD and query operations.

```dart
abstract class LoanService {
  /// Get all loans by status, sorted by due_date ASC.
  Future<List<Loan>> getLoans({String? status});

  /// Get a single loan by ID.
  Future<Loan?> getLoan(int id);

  /// Create a new loan. Returns the created loan with assigned ID.
  Future<Loan> createLoan(Loan loan);

  /// Update an existing loan.
  Future<void> updateLoan(Loan loan);

  /// Delete a loan by ID.
  Future<void> deleteLoan(int id);

  /// Mark a loan as returned. Sets status='returned' and returned_at=now.
  Future<void> markAsReturned(int id);

  /// Get statistics: total amount grouped by borrower (active loans only).
  Future<List<BorrowerStats>> getStatsByBorrower();
}
```

## BorrowerStats (value object)

```dart
class BorrowerStats {
  final String borrowerName;
  final double totalAmount;
  final int loanCount;
}
```

## NotificationService

Handles scheduling and cancelling iOS local notifications tied to loans.

```dart
abstract class NotificationService {
  /// Initialize the notification plugin and request iOS permissions.
  Future<void> init();

  /// Schedule a notification for a loan's due date at 9:00 AM.
  /// Uses loan.id as notification ID.
  Future<void> scheduleDueDateNotification(Loan loan);

  /// Cancel a scheduled notification for a loan.
  Future<void> cancelNotification(int loanId);

  /// Request notification permissions. Returns true if granted.
  Future<bool> requestPermissions();
}
```

## Integration Rules

1. **Create loan** → call `LoanService.createLoan()` then `NotificationService.scheduleDueDateNotification()` (skip if due_date is in the past).
2. **Mark as returned** → call `LoanService.markAsReturned()` then `NotificationService.cancelNotification()`.
3. **Delete loan** → call `NotificationService.cancelNotification()` then `LoanService.deleteLoan()`.
4. **Edit loan (due date changed)** → call `NotificationService.cancelNotification()`, then `LoanService.updateLoan()`, then `NotificationService.scheduleDueDateNotification()`.
