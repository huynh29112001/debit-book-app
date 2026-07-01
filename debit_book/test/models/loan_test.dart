import 'package:flutter_test/flutter_test.dart';
import 'package:debit_book/models/loan.dart';

void main() {
  final now = DateTime(2026, 6, 15);
  final due = DateTime(2026, 7, 1);

  group('Loan', () {
    test('fromMap creates correct Loan', () {
      final loan = Loan.fromMap({
        'id': 1,
        'borrower_name': 'Alice',
        'amount': 500.0,
        'due_date': due.toIso8601String(),
        'status': 'active',
        'notes': 'test',
        'created_at': now.toIso8601String(),
        'returned_at': null,
      });

      expect(loan.id, 1);
      expect(loan.borrowerName, 'Alice');
      expect(loan.amount, 500.0);
      expect(loan.dueDate, due);
      expect(loan.status, 'active');
      expect(loan.notes, 'test');
      expect(loan.createdAt, now);
      expect(loan.returnedAt, isNull);
    });

    test('toMap produces correct Map', () {
      final loan = Loan(
        id: 2,
        borrowerName: 'Bob',
        amount: 1000.0,
        dueDate: due,
        createdAt: now,
        notes: 'note',
      );
      final map = loan.toMap();

      expect(map['id'], 2);
      expect(map['borrower_name'], 'Bob');
      expect(map['amount'], 1000.0);
      expect(map['due_date'], due.toIso8601String());
      expect(map['status'], 'active');
      expect(map['notes'], 'note');
      expect(map['created_at'], now.toIso8601String());
    });

    test('copyWith returns modified copy', () {
      final loan = Loan(
        borrowerName: 'Alice',
        amount: 500.0,
        dueDate: due,
        createdAt: now,
      );
      final modified = loan.copyWith(id: 5, amount: 750.0);

      expect(modified.id, 5);
      expect(modified.amount, 750.0);
      expect(modified.borrowerName, 'Alice');
    });

    test('default status is active', () {
      final loan = Loan(
        borrowerName: 'Alice',
        amount: 100.0,
        dueDate: due,
        createdAt: now,
      );
      expect(loan.status, 'active');
    });
  });
}
