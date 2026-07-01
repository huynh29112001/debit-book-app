import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:debit_book/models/loan.dart';
import 'package:debit_book/services/database_service.dart';

void main() {
  late DatabaseService service;
  late Database db;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS loans (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              borrower_name TEXT NOT NULL,
              amount REAL NOT NULL CHECK(amount > 0),
              due_date TEXT NOT NULL,
              status TEXT NOT NULL DEFAULT 'active',
              notes TEXT,
              created_at TEXT NOT NULL,
              returned_at TEXT
            )
          ''');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_loans_status ON loans(status)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_loans_due_date ON loans(due_date)');
        },
      ),
    );
    service = DatabaseService(database: db);
  });

  tearDown(() async {
    await db.close();
  });

  Loan makeLoan({
    String name = 'Alice',
    double amount = 500.0,
    String dueDate = '2026-07-01',
  }) =>
      Loan(
        borrowerName: name,
        amount: amount,
        dueDate: DateTime.parse(dueDate),
        createdAt: DateTime(2026, 6, 15),
      );

  test('createLoan returns loan with id', () async {
    final result = await service.createLoan(makeLoan());
    expect(result.id, isNotNull);
    expect(result.id, greaterThan(0));
    expect(result.borrowerName, 'Alice');
  });

  test('getLoans returns all loans sorted by due_date', () async {
    await service.createLoan(makeLoan(dueDate: '2026-08-01'));
    await service.createLoan(makeLoan(dueDate: '2026-07-01'));
    await service.createLoan(makeLoan(dueDate: '2026-09-01'));

    final loans = await service.getLoans();
    expect(loans.length, 3);
    expect(loans[0].dueDate.isBefore(loans[1].dueDate), isTrue);
    expect(loans[1].dueDate.isBefore(loans[2].dueDate), isTrue);
  });

  test('getLoans with status filter', () async {
    await service.createLoan(makeLoan());
    final created = await service.createLoan(makeLoan());
    await service.markAsReturned(created.id!);

    final active = await service.getLoans(status: 'active');
    final returned = await service.getLoans(status: 'returned');
    expect(active.length, 1);
    expect(returned.length, 1);
  });

  test('markAsReturned changes status and sets returned_at', () async {
    final loan = await service.createLoan(makeLoan());
    await service.markAsReturned(loan.id!);

    final updated = await service.getLoan(loan.id!);
    expect(updated!.status, 'returned');
    expect(updated.returnedAt, isNotNull);
  });

  test('deleteLoan removes loan', () async {
    final loan = await service.createLoan(makeLoan());
    await service.deleteLoan(loan.id!);

    final result = await service.getLoan(loan.id!);
    expect(result, isNull);
  });

  test('getStatsByBorrower groups correctly (case-insensitive)', () async {
    await service.createLoan(makeLoan(name: 'Alice', amount: 300.0));
    await service.createLoan(makeLoan(name: 'alice', amount: 200.0));
    await service.createLoan(makeLoan(name: 'Bob', amount: 1000.0));

    final stats = await service.getStatsByBorrower();
    expect(stats.length, 2);
    expect(stats[0].borrowerName, 'Bob');
    expect(stats[0].totalAmount, 1000.0);
    expect(stats[1].totalAmount, 500.0);
    expect(stats[1].loanCount, 2);
  });

  test('getStatsByBorrower counts only active loans', () async {
    await service.createLoan(makeLoan(name: 'Alice', amount: 300.0));
    final returned =
        await service.createLoan(makeLoan(name: 'Alice', amount: 700.0));
    await service.markAsReturned(returned.id!);

    final stats = await service.getStatsByBorrower();
    expect(stats.length, 1);
    expect(stats[0].borrowerName, 'Alice');
    expect(stats[0].totalAmount, 300.0); // returned 700 excluded
    expect(stats[0].loanCount, 1);
  });

  test('getLoansByBorrower returns active + returned, chronological', () async {
    await service.createLoan(
        makeLoan(name: 'John', amount: 100.0, dueDate: '2026-09-01'));
    final mid = await service.createLoan(
        makeLoan(name: 'John', amount: 200.0, dueDate: '2026-07-01'));
    await service.createLoan(
        makeLoan(name: 'John', amount: 300.0, dueDate: '2026-08-01'));
    await service.markAsReturned(mid.id!); // returned must still be included
    await service.createLoan(makeLoan(name: 'Jane', amount: 999.0));

    final history = await service.getLoansByBorrower('John');
    expect(history.length, 3); // Jane excluded
    // chronological by due_date ascending
    expect(history[0].dueDate, DateTime.parse('2026-07-01'));
    expect(history[1].dueDate, DateTime.parse('2026-08-01'));
    expect(history[2].dueDate, DateTime.parse('2026-09-01'));
    // includes the returned one
    expect(history.where((l) => l.status == 'returned').length, 1);
  });

  test('getLoansByBorrower is case-insensitive', () async {
    await service.createLoan(makeLoan(name: 'John', amount: 100.0));
    await service.createLoan(makeLoan(name: 'john', amount: 200.0));

    final history = await service.getLoansByBorrower('JOHN');
    expect(history.length, 2);
  });
}
