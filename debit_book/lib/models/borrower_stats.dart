class BorrowerStats {
  final String borrowerName;
  final double totalAmount;
  final int loanCount;

  BorrowerStats({
    required this.borrowerName,
    required this.totalAmount,
    required this.loanCount,
  });

  factory BorrowerStats.fromMap(Map<String, dynamic> map) => BorrowerStats(
        borrowerName: map['borrower_name'] as String,
        totalAmount: (map['total_amount'] as num).toDouble(),
        loanCount: map['loan_count'] as int,
      );
}
