import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:debit_book/screens/loan_list_screen.dart';
import 'package:debit_book/services/database_service.dart';
import 'package:debit_book/services/notification_service.dart';
import 'package:debit_book/models/loan.dart';

class MockDatabaseService extends DatabaseService {
  final List<Loan> _loans;
  int deleteCalls = 0;

  MockDatabaseService({List<Loan>? loans})
      : _loans = loans ?? [],
        super();

  @override
  Future<List<Loan>> getLoans({String? status}) async {
    final filtered = status == null
        ? _loans
        : _loans.where((l) => l.status == status).toList();
    return List<Loan>.from(filtered);
  }

  @override
  Future<void> deleteLoan(int id) async {
    deleteCalls++;
    _loans.removeWhere((l) => l.id == id);
  }

  @override
  Future<void> markAsReturned(int id) async {
    final i = _loans.indexWhere((l) => l.id == id);
    if (i >= 0) _loans[i] = _loans[i].copyWith(status: 'returned');
  }
}

class MockNotificationService extends NotificationService {
  @override
  Future<void> init() async {}

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<void> scheduleDueDateNotification(Loan loan) async {}

  @override
  Future<void> cancelNotification(int id) async {}
}

void main() {
  Loan activeLoan() => Loan(
        id: 1,
        borrowerName: 'Alice',
        amount: 1000.0,
        dueDate: DateTime(2026, 7, 1),
        createdAt: DateTime(2026, 6, 1),
      );

  Loan returnedLoan() => Loan(
        id: 2,
        borrowerName: 'Bob',
        amount: 500.0,
        dueDate: DateTime(2026, 8, 1),
        status: 'returned',
        createdAt: DateTime(2026, 6, 1),
      );

  Widget createApp({List<Loan>? loans}) {
    return MaterialApp(
      home: LoanListScreen(
        databaseService: MockDatabaseService(loans: loans),
        notificationService: MockNotificationService(),
      ),
    );
  }

  testWidgets('default filter shows only active loans', (tester) async {
    await tester.pumpWidget(createApp(loans: [activeLoan(), returnedLoan()]));
    await tester.pumpAndSettle();
    expect(find.text('Alice'), findsOneWidget); // active shown
    expect(find.text('Bob'), findsNothing); // returned hidden by default
  });

  testWidgets('switching to All reveals returned loans, back hides again',
      (tester) async {
    await tester.pumpWidget(createApp(loans: [activeLoan(), returnedLoan()]));
    await tester.pumpAndSettle();

    // Switch to All
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);

    // Switch back to Active
    await tester.tap(find.text('Active'));
    await tester.pumpAndSettle();
    expect(find.text('Bob'), findsNothing);
  });

  testWidgets('active empty state shows when no active loans', (tester) async {
    await tester.pumpWidget(createApp(loans: [returnedLoan()]));
    await tester.pumpAndSettle();
    expect(find.text('No active loans.\nTap + to add a loan.'), findsOneWidget);
  });

  testWidgets('all-empty state shows when there are no loans at all',
      (tester) async {
    await tester.pumpWidget(createApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(
      find.text('No loans yet.\nTap + to add your first loan.'),
      findsOneWidget,
    );
  });

  testWidgets('shows FAB with add icon', (tester) async {
    await tester.pumpWidget(createApp());
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(
      find.widgetWithIcon(FloatingActionButton, Icons.add),
      findsOneWidget,
    );
  });

  testWidgets('confirming delete removes loan and shows Undo snackbar',
      (tester) async {
    final db = MockDatabaseService(loans: [activeLoan()]);
    await tester.pumpWidget(MaterialApp(
      home: LoanListScreen(
        databaseService: db,
        notificationService: MockNotificationService(),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(db.deleteCalls, 1);
    expect(find.text('Loan deleted'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
  });
}
