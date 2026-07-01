import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:debit_book/screens/borrower_loans_screen.dart';
import 'package:debit_book/services/database_service.dart';
import 'package:debit_book/models/loan.dart';

class MockDatabaseService extends DatabaseService {
  final List<Loan> byBorrower;
  MockDatabaseService(this.byBorrower) : super();

  @override
  Future<List<Loan>> getLoansByBorrower(String borrowerName) async =>
      List<Loan>.from(byBorrower);
}

void main() {
  Widget build(List<Loan> loans) => MaterialApp(
        home: BorrowerLoansScreen(
          databaseService: MockDatabaseService(loans),
          borrowerName: 'John',
        ),
      );

  testWidgets('shows borrower name in app bar', (tester) async {
    await tester.pumpWidget(build([]));
    await tester.pumpAndSettle();
    expect(find.text('John'), findsOneWidget);
  });

  testWidgets('lists all loans including returned', (tester) async {
    await tester.pumpWidget(build([
      Loan(
        id: 1,
        borrowerName: 'John',
        amount: 200.0,
        dueDate: DateTime(2026, 7, 1),
        createdAt: DateTime(2026, 6, 1),
      ),
      Loan(
        id: 2,
        borrowerName: 'John',
        amount: 300.0,
        dueDate: DateTime(2026, 8, 1),
        status: 'returned',
        createdAt: DateTime(2026, 6, 1),
      ),
    ]));
    await tester.pumpAndSettle();
    // Both amounts shown (active + returned)
    expect(find.textContaining('200'), findsOneWidget);
    expect(find.textContaining('300'), findsOneWidget);
    // Returned badge present
    expect(find.text('Returned'), findsOneWidget);
    // Read-only: no actions menu
    expect(find.byType(PopupMenuButton<String>), findsNothing);
  });

  testWidgets('shows empty state when borrower has no loans', (tester) async {
    await tester.pumpWidget(build([]));
    await tester.pumpAndSettle();
    expect(find.text('No loans for this person yet.'), findsOneWidget);
  });
}
