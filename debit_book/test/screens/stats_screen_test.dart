import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:debit_book/screens/stats_screen.dart';
import 'package:debit_book/services/database_service.dart';
import 'package:debit_book/models/borrower_stats.dart';
import 'package:debit_book/models/loan.dart';

class MockDatabaseService extends DatabaseService {
  List<BorrowerStats> _stats = [];

  MockDatabaseService() : super();

  void setStats(List<BorrowerStats> stats) => _stats = stats;

  @override
  Future<List<BorrowerStats>> getStatsByBorrower() async => _stats;

  @override
  Future<List<Loan>> getLoansByBorrower(String borrowerName) async => [
        Loan(
          id: 1,
          borrowerName: borrowerName,
          amount: 4242.0,
          dueDate: DateTime(2026, 7, 1),
          createdAt: DateTime(2026, 6, 1),
        ),
      ];
}

void main() {
  late MockDatabaseService mockDb;

  setUp(() {
    mockDb = MockDatabaseService();
  });

  Widget buildWidget() => MaterialApp(
        home: StatsScreen(databaseService: mockDb),
      );

  testWidgets('shows empty state when no stats', (tester) async {
    mockDb.setStats([]);
    await tester.pumpWidget(buildWidget());
    await tester.pumpAndSettle();
    expect(find.text('Statistics'), findsOneWidget);
    expect(find.text('No outstanding loans.\nPull down to refresh.'),
        findsOneWidget);
  });

  testWidgets('shows borrower stats when data exists', (tester) async {
    mockDb.setStats([
      BorrowerStats(borrowerName: 'Alice', totalAmount: 5000, loanCount: 2),
      BorrowerStats(borrowerName: 'Bob', totalAmount: 3000, loanCount: 1),
    ]);
    await tester.pumpWidget(buildWidget());
    await tester.pumpAndSettle();
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('2 active loans'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('1 active loan'), findsOneWidget);
  });

  testWidgets('shows total outstanding header', (tester) async {
    mockDb.setStats([
      BorrowerStats(borrowerName: 'Alice', totalAmount: 5000, loanCount: 1),
      BorrowerStats(borrowerName: 'Bob', totalAmount: 3000, loanCount: 1),
    ]);
    await tester.pumpWidget(buildWidget());
    await tester.pumpAndSettle();
    expect(find.textContaining('Total Outstanding:'), findsOneWidget);
  });

  testWidgets('tapping a borrower opens their loan history', (tester) async {
    mockDb.setStats([
      BorrowerStats(borrowerName: 'Alice', totalAmount: 5000, loanCount: 1),
    ]);
    await tester.pumpWidget(buildWidget());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Alice'));
    await tester.pumpAndSettle();

    // BorrowerLoansScreen loaded with the mocked loan (amount 4242).
    expect(find.textContaining('4242'), findsOneWidget);
  });
}
