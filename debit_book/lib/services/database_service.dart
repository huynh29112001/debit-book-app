import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/loan.dart';
import '../models/borrower_stats.dart';

class DatabaseService {
  static Database? _database;

  DatabaseService({Database? database}) {
    if (database != null) _database = database;
  }

  Future<Database> get database async {
    _database ??= await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'debit_book.db');
    return openDatabase(path, version: 1, onCreate: (db, version) async {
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
    });
  }

  Future<Loan> createLoan(Loan loan) async {
    final db = await database;
    final id = await db.insert('loans', loan.toMap());
    return loan.copyWith(id: id);
  }

  Future<List<Loan>> getLoans({String? status}) async {
    final db = await database;
    final maps = await db.query(
      'loans',
      where: status != null ? 'status = ?' : null,
      whereArgs: status != null ? [status] : null,
      orderBy: 'due_date ASC',
    );
    return maps.map((m) => Loan.fromMap(m)).toList();
  }

  Future<Loan?> getLoan(int id) async {
    final db = await database;
    final maps = await db.query('loans', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Loan.fromMap(maps.first);
  }

  /// All loans for a borrower (case-insensitive name match), active + returned,
  /// ordered by due_date ascending (earliest first).
  Future<List<Loan>> getLoansByBorrower(String borrowerName) async {
    final db = await database;
    final maps = await db.query(
      'loans',
      where: 'LOWER(borrower_name) = LOWER(?)',
      whereArgs: [borrowerName],
      orderBy: 'due_date ASC',
    );
    return maps.map((m) => Loan.fromMap(m)).toList();
  }

  Future<void> updateLoan(Loan loan) async {
    final db = await database;
    await db.update('loans', loan.toMap(), where: 'id = ?', whereArgs: [loan.id]);
  }

  Future<void> deleteLoan(int id) async {
    final db = await database;
    await db.delete('loans', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> markAsReturned(int id) async {
    final db = await database;
    await db.update(
      'loans',
      {'status': 'returned', 'returned_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<BorrowerStats>> getStatsByBorrower() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT MIN(borrower_name) AS borrower_name,
             SUM(amount) AS total_amount,
             COUNT(*) AS loan_count
      FROM loans
      WHERE status = 'active'
      GROUP BY LOWER(borrower_name)
      ORDER BY total_amount DESC
    ''');
    return maps.map((m) => BorrowerStats.fromMap(m)).toList();
  }
}
