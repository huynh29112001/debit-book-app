import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:debit_book/screens/loan_form_screen.dart';
import 'package:debit_book/models/loan.dart';

void main() {
  Widget buildWidget({Loan? loan, Future<void> Function(Loan)? onSave}) {
    return MaterialApp(
      home: LoanFormScreen(
        loan: loan,
        onSave: onSave ?? (_) async {},
      ),
    );
  }

  Loan makeLoan() => Loan(
        id: 1,
        borrowerName: 'John',
        amount: 100.0,
        dueDate: DateTime(2026, 12, 31),
        createdAt: DateTime(2026, 1, 1),
        notes: 'test note',
      );

  testWidgets('shows Add Loan title when no loan provided', (tester) async {
    await tester.pumpWidget(buildWidget());
    expect(find.text('Add Loan'), findsOneWidget);
  });

  testWidgets('shows Edit Loan title when loan provided', (tester) async {
    await tester.pumpWidget(buildWidget(loan: makeLoan()));
    expect(find.text('Edit Loan'), findsOneWidget);
  });

  testWidgets('shows validation error when name is empty', (tester) async {
    await tester.pumpWidget(buildWidget());
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Name is required'), findsOneWidget);
  });

  testWidgets('shows validation error when amount is empty', (tester) async {
    await tester.pumpWidget(buildWidget());
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Borrower Name'), 'Alice');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Amount is required'), findsOneWidget);
  });

  testWidgets('shows validation error when amount is zero', (tester) async {
    await tester.pumpWidget(buildWidget());
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Borrower Name'), 'Alice');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Amount'), '0');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Amount must be greater than 0'), findsOneWidget);
  });

  testWidgets('calls onSave with correct data in edit mode', (tester) async {
    Loan? savedLoan;
    final existingLoan = makeLoan();

    await tester.pumpWidget(buildWidget(
      loan: existingLoan,
      onSave: (loan) async {
        savedLoan = loan;
      },
    ));

    // Clear and re-enter name and amount
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Borrower Name'), 'Alice');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Amount'), '250');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(savedLoan, isNotNull);
    expect(savedLoan!.borrowerName, 'Alice');
    expect(savedLoan!.amount, 250.0);
    expect(savedLoan!.dueDate, DateTime(2026, 12, 31));
  });
}
