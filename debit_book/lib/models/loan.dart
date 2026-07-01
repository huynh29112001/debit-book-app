class Loan {
  final int? id;
  final String borrowerName;
  final double amount;
  final DateTime dueDate;
  final String status;
  final String? notes;
  final DateTime createdAt;
  final DateTime? returnedAt;

  Loan({
    this.id,
    required this.borrowerName,
    required this.amount,
    required this.dueDate,
    this.status = 'active',
    this.notes,
    required this.createdAt,
    this.returnedAt,
  });

  factory Loan.fromMap(Map<String, dynamic> map) => Loan(
        id: map['id'] as int?,
        borrowerName: map['borrower_name'] as String,
        amount: (map['amount'] as num).toDouble(),
        dueDate: DateTime.parse(map['due_date'] as String),
        status: map['status'] as String? ?? 'active',
        notes: map['notes'] as String?,
        createdAt: DateTime.parse(map['created_at'] as String),
        returnedAt: map['returned_at'] != null
            ? DateTime.parse(map['returned_at'] as String)
            : null,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'borrower_name': borrowerName,
        'amount': amount,
        'due_date': dueDate.toIso8601String(),
        'status': status,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
        'returned_at': returnedAt?.toIso8601String(),
      };

  Loan copyWith({
    int? id,
    String? borrowerName,
    double? amount,
    DateTime? dueDate,
    String? status,
    String? notes,
    DateTime? createdAt,
    DateTime? returnedAt,
  }) =>
      Loan(
        id: id ?? this.id,
        borrowerName: borrowerName ?? this.borrowerName,
        amount: amount ?? this.amount,
        dueDate: dueDate ?? this.dueDate,
        status: status ?? this.status,
        notes: notes ?? this.notes,
        createdAt: createdAt ?? this.createdAt,
        returnedAt: returnedAt ?? this.returnedAt,
      );
}
