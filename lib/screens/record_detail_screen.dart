import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../db/database_helper.dart';
import '../models/bill_record.dart';
import '../utils/app_theme.dart';
import '../utils/billing_calculator.dart';

class RecordDetailScreen extends StatefulWidget {
  final int recordId;

  const RecordDetailScreen({super.key, required this.recordId});

  @override
  State<RecordDetailScreen> createState() => _RecordDetailScreenState();
}

class _RecordDetailScreenState extends State<RecordDetailScreen> {
  final _dbHelper = DatabaseHelper();
  BillRecord? _record;
  bool _isEditing = false;
  bool _loading = true;

  final _formKey = GlobalKey<FormState>();
  final _unitsController = TextEditingController();
  String? _selectedMonth;
  double _rebatePercent = 0.0;

  @override
  void initState() {
    super.initState();
    _loadRecord();
  }

  @override
  void dispose() {
    _unitsController.dispose();
    super.dispose();
  }

  Future<void> _loadRecord() async {
    final r = await _dbHelper.getRecordById(widget.recordId);
    if (r != null) {
      setState(() {
        _record = r;
        _selectedMonth = r.month;
        _unitsController.text = r.unitUsed.toStringAsFixed(0);
        _rebatePercent = r.rebatePercentage;
        _loading = false;
      });
    }
  }

  Future<void> _saveEdit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMonth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a month.'),
          backgroundColor: AppTheme.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final units = double.parse(_unitsController.text.trim());
    final total = BillingCalculator.calculateTotalCharges(units);
    final final_ = BillingCalculator.calculateFinalCost(total, _rebatePercent);

    final updated = BillRecord(
      id: _record!.id,
      month: _selectedMonth!,
      unitUsed: units,
      totalCharges: total,
      rebatePercentage: _rebatePercent,
      finalCost: final_,
    );

    await _dbHelper.updateRecord(updated);

    setState(() {
      _record = updated;
      _isEditing = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Record updated successfully!'),
          backgroundColor: AppTheme.successGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _deleteRecord() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Record'),
        content: const Text('Are you sure you want to delete this record?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _dbHelper.deleteRecord(_record!.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.receipt, color: Colors.amber, size: 20),
            const SizedBox(width: 8),
            Text(_isEditing ? 'Edit Record' : 'Record Details'),
          ],
        ),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Edit',
              onPressed: () => setState(() => _isEditing = true),
            ),
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              tooltip: 'Delete',
              onPressed: _deleteRecord,
            ),
          if (_isEditing)
            TextButton(
              onPressed: () {
                setState(() {
                  _isEditing = false;
                  _selectedMonth = _record!.month;
                  _unitsController.text = _record!.unitUsed.toStringAsFixed(0);
                  _rebatePercent = _record!.rebatePercentage;
                });
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _record == null
          ? const Center(child: Text('Record not found'))
          : _isEditing
          ? _buildEditForm()
          : _buildDetailView(),
    );
  }

  Widget _buildDetailView() {
    final r = _record!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Month header card
          Card(
            color: AppTheme.primary,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_month,
                    color: Colors.white,
                    size: 40,
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Billing Month',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        r.month,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _detailRow(
                    Icons.bolt,
                    'Units Used',
                    '${r.unitUsed.toStringAsFixed(0)} kWh',
                  ),
                  const Divider(height: 20),
                  _detailRow(
                    Icons.receipt,
                    'Total Charges',
                    'RM ${r.totalCharges.toStringAsFixed(3)}',
                  ),
                  const Divider(height: 20),
                  _detailRow(
                    Icons.percent,
                    'Rebate',
                    '${r.rebatePercentage.toStringAsFixed(1)}%',
                  ),
                  const Divider(height: 20),
                  _detailRow(
                    Icons.payments,
                    'Final Cost',
                    'RM ${r.finalCost.toStringAsFixed(2)}',
                    highlight: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Breakdown
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.analytics_outlined,
                        color: AppTheme.primary,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Charges Breakdown',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...BillingCalculator.getChargesBreakdown(r.unitUsed)
                      .split('\n')
                      .map(
                        (line) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.arrow_right,
                                color: AppTheme.accent,
                                size: 18,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                line,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _isEditing = true),
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _deleteRecord,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.errorRed,
                  ),
                  icon: const Icon(Icons.delete, size: 18),
                  label: const Text('Delete'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    IconData icon,
    String label,
    String value, {
    bool highlight = false,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: highlight ? AppTheme.primary : AppTheme.textLight,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: AppTheme.textMedium,
              fontSize: highlight ? 15 : 14,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: highlight ? FontWeight.bold : FontWeight.w600,
            fontSize: highlight ? 18 : 14,
            color: highlight ? AppTheme.primary : AppTheme.textDark,
          ),
        ),
      ],
    );
  }

  Widget _buildEditForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Edit Bill Record',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  initialValue: _selectedMonth,
                  decoration: const InputDecoration(
                    labelText: 'Billing Month',
                    prefixIcon: Icon(
                      Icons.calendar_month,
                      color: AppTheme.primary,
                    ),
                  ),
                  items: kMonths
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedMonth = v),
                  validator: (v) => v == null ? 'Please select a month' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _unitsController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d+\.?\d{0,2}'),
                    ),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Units Used (kWh)',
                    prefixIcon: Icon(Icons.bolt, color: AppTheme.primary),
                    suffixText: 'kWh',
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'Please enter units used';
                    }
                    final n = double.tryParse(v);
                    if (n == null) {
                      return 'Invalid number';
                    }
                    if (n < 1) {
                      return 'Minimum is 1 kWh';
                    }
                    if (n > 1000) {
                      return 'Maximum is 1000 kWh';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Rebate %',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textMedium,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_rebatePercent.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _rebatePercent,
                  min: 0,
                  max: 5,
                  divisions: 10,
                  label: '${_rebatePercent.toStringAsFixed(1)}%',
                  onChanged: (v) => setState(() => _rebatePercent = v),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saveEdit,
                    icon: const Icon(Icons.save),
                    label: const Text('Save Changes'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
