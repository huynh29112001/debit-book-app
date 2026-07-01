import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/loan.dart';
import '../utils/permission_helper.dart';

class LoanFormScreen extends StatefulWidget {
  final Loan? loan;
  final Future<void> Function(Loan loan) onSave;

  /// Optional — when provided, a non-blocking notification-permission request
  /// is made the first time a new loan is created (FR-004).
  final PermissionHelper? permissionHelper;

  const LoanFormScreen({
    super.key,
    this.loan,
    required this.onSave,
    this.permissionHelper,
  });

  @override
  State<LoanFormScreen> createState() => _LoanFormScreenState();
}

class _LoanFormScreenState extends State<LoanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.loan?.borrowerName);
    _amountController = TextEditingController(
      text: widget.loan?.amount.toString() ?? '',
    );
    _notesController = TextEditingController(text: widget.loan?.notes);
    _dueDate = widget.loan?.dueDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dueDate == null) return;

    final isNew = widget.loan == null;

    // First-time, contextual permission request for new loans. Non-blocking:
    // saving proceeds regardless of the outcome (FR-004, FR-008).
    if (isNew && widget.permissionHelper != null) {
      await widget.permissionHelper!.ensureNotificationPermission();
    }

    final loan = Loan(
      id: widget.loan?.id,
      borrowerName: _nameController.text.trim(),
      amount: double.parse(_amountController.text.trim()),
      dueDate: _dueDate!,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      createdAt: widget.loan?.createdAt ?? DateTime.now(),
      status: widget.loan?.status ?? 'active',
    );

    await widget.onSave(loan);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.loan != null ? 'Edit Loan' : 'Add Loan')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Borrower Name'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Amount'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Amount is required';
                  final amount = double.tryParse(v.trim());
                  if (amount == null || amount <= 0) {
                    return 'Amount must be greater than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _pickDate,
                child: AbsorbPointer(
                  child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Due Date',
                      hintText: 'Tap to select',
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    controller: TextEditingController(
                      text: _dueDate != null
                          ? DateFormat('yyyy-MM-dd').format(_dueDate!)
                          : '',
                    ),
                    validator: (_) =>
                        _dueDate == null ? 'Due date is required' : null,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'Notes (optional)'),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submit,
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
