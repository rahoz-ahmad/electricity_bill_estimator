import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../db/database_helper.dart';
import '../models/bill_record.dart';
import '../utils/billing_calculator.dart';
import '../utils/app_theme.dart';
import 'records_list_screen.dart';
import 'about_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _unitsController = TextEditingController();
  final _dbHelper = DatabaseHelper();

  String? _selectedMonth;
  double _rebatePercent = 0.0;
  double? _totalCharges;
  double? _finalCost;
  String _breakdown = '';
  bool _resultVisible = false;
  int _currentIndex = 0;

  @override
  void dispose() {
    _unitsController.dispose();
    super.dispose();
  }

  void _calculate() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMonth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Please select a month.'),
          backgroundColor: AppTheme.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final units = double.parse(_unitsController.text.trim());
    final total = BillingCalculator.calculateTotalCharges(units);
    final final_ = BillingCalculator.calculateFinalCost(total, _rebatePercent);
    final breakdown = BillingCalculator.getChargesBreakdown(units);

    setState(() {
      _totalCharges = total;
      _finalCost = final_;
      _breakdown = breakdown;
      _resultVisible = true;
    });
  }

  Future<void> _saveRecord() async {
    if (!_resultVisible || _totalCharges == null || _finalCost == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Please calculate first before saving.'),
          backgroundColor: AppTheme.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final record = BillRecord(
      month: _selectedMonth!,
      unitUsed: double.parse(_unitsController.text.trim()),
      totalCharges: _totalCharges!,
      rebatePercentage: _rebatePercent,
      finalCost: _finalCost!,
    );

    await _dbHelper.insertRecord(record);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Record saved successfully!'),
          backgroundColor: AppTheme.successGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
      _resetForm();
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    setState(() {
      _selectedMonth = null;
      _unitsController.clear();
      _rebatePercent = 0.0;
      _totalCharges = null;
      _finalCost = null;
      _breakdown = '';
      _resultVisible = false;
    });
  }

  Widget _buildCalculatorPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Info banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.accent.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: AppTheme.accentDark,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Enter your monthly electricity usage details below to estimate your bill.',
                    style: TextStyle(color: AppTheme.textMedium, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Input Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeader('Bill Details', Icons.edit_note),
                    const SizedBox(height: 16),

                    // Month Dropdown
                    DropdownButtonFormField<String>(
                      initialValue: _selectedMonth,
                      decoration: const InputDecoration(
                        labelText: 'Billing Month',
                        prefixIcon: Icon(
                          Icons.calendar_month,
                          color: AppTheme.primary,
                        ),
                      ),
                      hint: const Text('Select month'),
                      items: kMonths
                          .map(
                            (m) => DropdownMenuItem(value: m, child: Text(m)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _selectedMonth = v),
                      validator: (v) =>
                          v == null ? 'Please select a month' : null,
                    ),
                    const SizedBox(height: 16),

                    // Units Input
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
                        helperText: 'Enter a value between 1 and 1000 kWh',
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Please enter units used';
                        }
                        final n = double.tryParse(v);
                        if (n == null) {
                          return 'Please enter a valid number';
                        }
                        if (n < 1) {
                          return 'Minimum value is 1 kWh';
                        }
                        if (n > 1000) {
                          return 'Maximum value is 1000 kWh';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Rebate Slider
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Rebate Percentage',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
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
                              fontSize: 14,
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          '0%',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textLight,
                          ),
                        ),
                        Text(
                          '2.5%',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textLight,
                          ),
                        ),
                        Text(
                          '5%',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textLight,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _calculate,
                  icon: const Icon(Icons.calculate, size: 20),
                  label: const Text('Calculate'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _resetForm,
                  icon: const Icon(Icons.refresh, size: 20),
                  label: const Text('Reset'),
                ),
              ),
            ],
          ),

          // Result Card
          if (_resultVisible) ...[
            const SizedBox(height: 20),
            _buildResultCard(),
          ],
        ],
      ),
    );
  }

  Widget _buildResultCard() {
    return Card(
      color: AppTheme.primary,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.receipt_long, color: Colors.white, size: 22),
                SizedBox(width: 8),
                Text(
                  'Calculation Result',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _resultRow('Month', _selectedMonth ?? ''),
            _resultRow('Units Used', '${_unitsController.text} kWh'),
            const Divider(color: Colors.white24, height: 20),

            if (_breakdown.isNotEmpty) ...[
              const Text(
                'Charges Breakdown:',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              ..._breakdown
                  .split('\n')
                  .map(
                    (line) => Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        '  • $line',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              const Divider(color: Colors.white24, height: 20),
            ],

            _resultRow(
              'Total Charges',
              'RM ${_totalCharges!.toStringAsFixed(3)}',
            ),
            _resultRow('Rebate', '${_rebatePercent.toStringAsFixed(1)}%'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Final Cost',
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'RM ${_finalCost!.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveRecord,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.primary,
                ),
                icon: const Icon(Icons.save_alt),
                label: const Text('Save to Records'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primary, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppTheme.textDark,
          ),
        ),
      ],
    );
  }

  // Rate table info page
  Widget _buildRateTablePage() {
    const rows = [
      ['1 – 200 kWh', '21.8 sen/kWh', 'Block 1'],
      ['201 – 300 kWh', '33.4 sen/kWh', 'Block 2'],
      ['301 – 600 kWh', '51.6 sen/kWh', 'Block 3'],
      ['601 – 1000 kWh', '54.6 sen/kWh', 'Block 4'],
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionHeader('Tariff Rate Table', Icons.table_chart),
                  const SizedBox(height: 4),
                  const Text(
                    'Electricity charges are based on tiered block pricing. The more you use, the higher the rate per unit.',
                    style: TextStyle(color: AppTheme.textLight, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  Table(
                    border: TableBorder.all(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    columnWidths: const {
                      0: FlexColumnWidth(2),
                      1: FlexColumnWidth(2),
                      2: FlexColumnWidth(1.5),
                    },
                    children: [
                      TableRow(
                        decoration: const BoxDecoration(
                          color: AppTheme.primary,
                        ),
                        children: ['Usage Range', 'Rate', 'Block']
                            .map(
                              (h) => Padding(
                                padding: const EdgeInsets.all(10),
                                child: Text(
                                  h,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      ...rows.asMap().entries.map(
                        (e) => TableRow(
                          decoration: BoxDecoration(
                            color: e.key.isEven
                                ? Colors.white
                                : AppTheme.background,
                          ),
                          children: e.value
                              .map(
                                (cell) => Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Text(
                                    cell,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionHeader(
                    'Sample Calculation',
                    Icons.calculate_outlined,
                  ),
                  const SizedBox(height: 12),
                  _sampleCalcRow('150 kWh', '150 × 0.218 = RM 32.70'),
                  _sampleCalcRow(
                    '250 kWh',
                    '(200×0.218) + (50×0.334) = RM 60.30',
                  ),
                  _sampleCalcRow(
                    '467 kWh',
                    '43.60 + 33.40 + (167×0.516) = RM 163.17',
                  ),
                  _sampleCalcRow(
                    '551 kWh',
                    '43.60 + 33.40 + (251×0.516) = RM 206.52',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionHeader('Rebate Formula', Icons.percent),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.background,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Final Cost = Total Charges − (Total Charges × Rebate%)\n\nExample: RM32 − (32 × 5%) = RM 30.40',
                      style: TextStyle(fontFamily: 'monospace', fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sampleCalcRow(String input, String result) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 80,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              input,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: AppTheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              result,
              style: const TextStyle(fontSize: 13, color: AppTheme.textMedium),
            ),
          ),
        ],
      ),
    );
  }

  final List<String> _pageTitles = [
    'Bill Estimator',
    'Tariff Rates',
    'Records',
    'About',
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildCalculatorPage(),
      _buildRateTablePage(),
      const RecordsListScreen(),
      const AboutScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bolt, color: Colors.amber, size: 22),
            const SizedBox(width: 8),
            Text(_pageTitles[_currentIndex]),
          ],
        ),
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.calculate),
            label: 'Calculator',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.table_chart),
            label: 'Rates',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Records'),
          BottomNavigationBarItem(icon: Icon(Icons.info), label: 'About'),
        ],
      ),
    );
  }
}
