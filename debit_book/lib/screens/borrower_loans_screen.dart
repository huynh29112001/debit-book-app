import 'package:flutter/material.dart';

import '../models/loan.dart';
import '../services/database_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/loan_card.dart';

/// Read-only history of all loans for a single borrower (active + returned),
/// ordered chronologically by due date.
class BorrowerLoansScreen extends StatefulWidget {
  final DatabaseService databaseService;
  final String borrowerName;

  const BorrowerLoansScreen({
    super.key,
    required this.databaseService,
    required this.borrowerName,
  });

  @override
  State<BorrowerLoansScreen> createState() => _BorrowerLoansScreenState();
}

class _BorrowerLoansScreenState extends State<BorrowerLoansScreen> {
  List<Loan>? _loans;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final loans =
        await widget.databaseService.getLoansByBorrower(widget.borrowerName);
    if (!mounted) return;
    setState(() => _loans = loans);
  }

  @override
  Widget build(BuildContext context) {
    final loans = _loans;
    return Scaffold(
      appBar: AppBar(title: Text(widget.borrowerName)),
      body: loans == null
          ? const Center(child: CircularProgressIndicator())
          : loans.isEmpty
              ? const EmptyState(
                  icon: Icons.history,
                  message: 'No loans for this person yet.',
                )
              : ListView.builder(
                  itemCount: loans.length,
                  itemBuilder: (_, index) => LoanCard(loan: loans[index]),
                ),
    );
  }
}
