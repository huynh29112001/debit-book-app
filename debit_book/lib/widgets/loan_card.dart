import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/loan.dart';

/// Visual state of a loan, used to drive distinct, scannable styling.
enum LoanVisualState { active, dueToday, overdue, returned }

class LoanCard extends StatelessWidget {
  final Loan loan;
  final VoidCallback? onTap;
  final VoidCallback? onMarkReturned;
  final VoidCallback? onDelete;

  const LoanCard({
    super.key,
    required this.loan,
    this.onTap,
    this.onMarkReturned,
    this.onDelete,
  });

  LoanVisualState get _state {
    if (loan.status == 'returned') return LoanVisualState.returned;
    final now = DateTime.now();
    final due = loan.dueDate;
    final isSameDay =
        due.year == now.year && due.month == now.month && due.day == now.day;
    if (isSameDay) return LoanVisualState.dueToday;
    if (due.isBefore(DateTime(now.year, now.month, now.day))) {
      return LoanVisualState.overdue;
    }
    return LoanVisualState.active;
  }

  String get _formattedAmount {
    final amount = loan.amount;
    return amount == amount.roundToDouble()
        ? '₫${amount.toInt()}'
        : '₫${amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = _state;

    // Read-only mode: no action callbacks => hide the trailing actions menu.
    final isReadOnly = onMarkReturned == null && onDelete == null;

    // Per-state accent + badge.
    Color? borderColor;
    Widget? badge;
    switch (state) {
      case LoanVisualState.overdue:
        borderColor = scheme.error;
        badge = _Badge(label: 'Overdue', color: scheme.error);
        break;
      case LoanVisualState.dueToday:
        borderColor = Colors.orange;
        badge = const _Badge(label: 'Due today', color: Colors.orange);
        break;
      case LoanVisualState.returned:
        badge = _Badge(label: 'Returned', color: scheme.outline);
        break;
      case LoanVisualState.active:
        break;
    }

    final isReturned = state == LoanVisualState.returned;

    final card = Card(
      shape: borderColor != null
          ? RoundedRectangleBorder(
              side: BorderSide(color: borderColor, width: 1.5),
              borderRadius: BorderRadius.circular(12),
            )
          : null,
      child: ListTile(
        onTap: onTap,
        title: Row(
          children: [
            Expanded(
              child: Text(
                loan.borrowerName,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  decoration:
                      isReturned ? TextDecoration.lineThrough : null,
                  color: isReturned ? scheme.onSurfaceVariant : null,
                ),
              ),
            ),
            if (badge != null) badge,
          ],
        ),
        subtitle: Text(
          '$_formattedAmount • ${DateFormat('dd MMM yyyy').format(loan.dueDate)}',
        ),
        trailing: isReadOnly
            ? null
            : PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'returned') onMarkReturned?.call();
                  if (value == 'delete') onDelete?.call();
                },
                itemBuilder: (_) => [
                  if (loan.status == 'active')
                    const PopupMenuItem(
                      value: 'returned',
                      child: Text('Mark as Returned'),
                    ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete'),
                  ),
                ],
              ),
      ),
    );

    if (isReturned) {
      return Opacity(opacity: 0.6, child: card);
    }
    return card;
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }
}
