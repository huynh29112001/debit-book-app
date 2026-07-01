import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/loan.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../utils/permission_helper.dart';
import '../widgets/empty_state.dart';
import '../widgets/loan_card.dart';
import 'loan_form_screen.dart';

/// Loans list view filter: active-only (default) or all (incl. returned).
enum LoanFilter { active, all }

class LoanListScreen extends StatefulWidget {
  final DatabaseService databaseService;
  final NotificationService notificationService;
  final PermissionHelper? permissionHelper;

  const LoanListScreen({
    super.key,
    required this.databaseService,
    required this.notificationService,
    this.permissionHelper,
  });

  @override
  State<LoanListScreen> createState() => _LoanListScreenState();
}

class _LoanListScreenState extends State<LoanListScreen> {
  List<Loan> _loans = [];
  bool _hintShown = false;
  LoanFilter _filter = LoanFilter.active;

  @override
  void initState() {
    super.initState();
    _loadLoans();
  }

  Future<void> _loadLoans() async {
    final loans = await widget.databaseService.getLoans(
      status: _filter == LoanFilter.active ? 'active' : null,
    );
    if (!mounted) return;
    setState(() => _loans = loans);
  }

  void _onFilterChanged(LoanFilter filter) {
    setState(() => _filter = filter);
    _loadLoans();
  }

  /// Debug-only: requests permission, shows one notification immediately, and
  /// schedules another ~10s out. The snackbar reports the permission result so
  /// we can tell whether the OS is allowing our notifications at all.
  Future<void> _sendTestNotification() async {
    final granted = await widget.notificationService.requestPermissions();
    final canExact = await widget.notificationService.canScheduleExactAlarms();
    await widget.notificationService.showTestNotificationNow();
    await widget.notificationService.scheduleTestInSeconds(10);
    _showSnack(
      'Permission: ${granted ? "granted" : "DENIED"} • '
      'Exact alarms: ${canExact ? "yes" : "no"} • '
      'sent now + scheduled 10s',
    );
  }

  void _showSnack(String message, {SnackBarAction? action}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  /// Non-blocking hint: if reminders aren't granted, offer a way to enable
  /// them later without interrupting the user (FR-008).
  Future<void> _maybeShowPermissionHint() async {
    if (_hintShown || widget.permissionHelper == null || _loans.isEmpty) return;
    _hintShown = true;
    try {
      final granted = await widget.permissionHelper!.isNotificationGranted();
      if (!granted) {
        _showSnack(
          'Enable notifications to get loan due-date reminders.',
          action: SnackBarAction(
            label: 'Settings',
            onPressed: () => widget.permissionHelper!.openSettings(),
          ),
        );
      }
    } catch (_) {
      // Permission status unavailable (e.g. in tests) — ignore silently.
    }
  }

  void _navigateToForm({Loan? loan}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LoanFormScreen(
          loan: loan,
          permissionHelper: widget.permissionHelper,
          onSave: (savedLoan) async {
            if (loan != null) {
              await widget.notificationService.cancelNotification(loan.id!);
              await widget.databaseService.updateLoan(savedLoan);
              if (savedLoan.status == 'active') {
                // Schedules the first-overdue-morning reminder; the service
                // no-ops if that time has already passed.
                await widget.notificationService
                    .scheduleDueDateNotification(savedLoan);
              }
              _showSnack('Loan updated');
            } else {
              final created =
                  await widget.databaseService.createLoan(savedLoan);
              await widget.notificationService
                  .scheduleDueDateNotification(created);
              _showSnack('Loan saved');
            }
            await _loadLoans();
          },
        ),
      ),
    );
  }

  Future<void> _markReturned(Loan loan) async {
    await widget.databaseService.markAsReturned(loan.id!);
    await widget.notificationService.cancelNotification(loan.id!);
    await _loadLoans();
    _showSnack('${loan.borrowerName}\'s loan marked as returned');
  }

  Future<void> _deleteLoan(Loan loan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Loan'),
        content: Text(
          'Are you sure you want to delete ${loan.borrowerName}\'s loan? '
          'This cannot be undone after the snackbar disappears.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.notificationService.cancelNotification(loan.id!);
      await widget.databaseService.deleteLoan(loan.id!);
      await _loadLoans();
      _showSnack(
        'Loan deleted',
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => _undoDelete(loan),
        ),
      );
    }
  }

  Future<void> _undoDelete(Loan loan) async {
    // Re-create the deleted loan and reschedule its overdue reminder.
    final restored = await widget.databaseService.createLoan(
      loan.copyWith(id: null),
    );
    if (restored.status == 'active') {
      // Service no-ops if the first-overdue morning has already passed.
      await widget.notificationService.scheduleDueDateNotification(restored);
    }
    await _loadLoans();
  }

  @override
  Widget build(BuildContext context) {
    // Surface the permission hint once loans exist.
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _maybeShowPermissionHint());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Debit Book'),
        actions: [
          if (kDebugMode)
            IconButton(
              icon: const Icon(Icons.notifications_active_outlined),
              tooltip: 'Send test notification (debug)',
              onPressed: _sendTestNotification,
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SegmentedButton<LoanFilter>(
              segments: const [
                ButtonSegment(
                  value: LoanFilter.active,
                  label: Text('Active'),
                  icon: Icon(Icons.pending_actions),
                ),
                ButtonSegment(
                  value: LoanFilter.all,
                  label: Text('All'),
                  icon: Icon(Icons.list_alt),
                ),
              ],
              selected: {_filter},
              onSelectionChanged: (s) => _onFilterChanged(s.first),
            ),
          ),
          Expanded(
            child: _loans.isEmpty
                ? EmptyState(
                    icon: Icons.account_balance_wallet_outlined,
                    message: _filter == LoanFilter.active
                        ? 'No active loans.\nTap + to add a loan.'
                        : 'No loans yet.\nTap + to add your first loan.',
                    actionLabel: 'Add Loan',
                    onAction: () => _navigateToForm(),
                  )
                : ListView.builder(
                    itemCount: _loans.length,
                    itemBuilder: (_, index) {
                      final loan = _loans[index];
                      return LoanCard(
                        loan: loan,
                        onTap: () => _navigateToForm(loan: loan),
                        onMarkReturned: () => _markReturned(loan),
                        onDelete: () => _deleteLoan(loan),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
