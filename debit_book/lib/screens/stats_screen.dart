import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/borrower_stats.dart';
import '../services/database_service.dart';
import '../widgets/empty_state.dart';
import 'borrower_loans_screen.dart';

class StatsScreen extends StatefulWidget {
  final DatabaseService databaseService;

  const StatsScreen({super.key, required this.databaseService});

  @override
  State<StatsScreen> createState() => StatsScreenState();
}

class StatsScreenState extends State<StatsScreen> {
  List<BorrowerStats> _stats = [];
  double _grandTotal = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  /// Public entry point so the parent can refresh stats when this tab is shown.
  Future<void> reload() => _loadStats();

  Future<void> _loadStats() async {
    final stats = await widget.databaseService.getStatsByBorrower();
    if (!mounted) return;
    setState(() {
      _stats = stats;
      _grandTotal = stats.fold(0, (sum, s) => sum + s.totalAmount);
    });
  }

  String _formatAmount(double amount) {
    final f = NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0);
    return f.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loadStats,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: _stats.isEmpty
            ? LayoutBuilder(
                builder: (context, constraints) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(
                      height: constraints.maxHeight,
                      child: const EmptyState(
                        icon: Icons.bar_chart_outlined,
                        message:
                            'No outstanding loans.\nPull down to refresh.',
                      ),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: _stats.length + 1,
                itemBuilder: (_, index) {
                  if (index == 0) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      color: Theme.of(context).colorScheme.primaryContainer,
                      child: Text(
                        'Total Outstanding: ${_formatAmount(_grandTotal)}',
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  final stat = _stats[index - 1];
                  return ListTile(
                    leading: CircleAvatar(
                      child: Text(stat.borrowerName[0].toUpperCase()),
                    ),
                    title: Text(stat.borrowerName),
                    subtitle: Text(
                        '${stat.loanCount} active loan${stat.loanCount > 1 ? 's' : ''}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _formatAmount(stat.totalAmount),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BorrowerLoansScreen(
                            databaseService: widget.databaseService,
                            borrowerName: stat.borrowerName,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
      ),
    );
  }
}
