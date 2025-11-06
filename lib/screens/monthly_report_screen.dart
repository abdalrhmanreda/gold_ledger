import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../utils/constants.dart';

/// Monthly Report Screen
/// Shows detailed monthly statistics and reports
class MonthlyReportScreen extends StatefulWidget {
  const MonthlyReportScreen({super.key});

  @override
  State<MonthlyReportScreen> createState() => _MonthlyReportScreenState();
}

class _MonthlyReportScreenState extends State<MonthlyReportScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  int? _selectedYear;
  int? _selectedMonth;
  Map<String, double>? _reportData;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedYear = now.year;
    _selectedMonth = now.month;
    _loadReport();
  }

  Future<void> _loadReport() async {
    if (_selectedYear == null || _selectedMonth == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final data = await _dbHelper.getMonthlyReport(_selectedYear!, _selectedMonth!);
      setState(() {
        _reportData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading report: $e')),
        );
      }
    }
  }

  Future<void> _selectMonth() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedYear != null && _selectedMonth != null
          ? DateTime(_selectedYear!, _selectedMonth!)
          : DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Select Month for Report',
    );

    if (picked != null) {
      setState(() {
        _selectedYear = picked.year;
        _selectedMonth = picked.month;
      });
      await _loadReport();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly Report'),
      ),
      body: Column(
        children: [
          // Month Selector
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.grey[100],
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _selectMonth,
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      _selectedYear != null && _selectedMonth != null
                          ? '${DateFormat('MMMM yyyy').format(DateTime(_selectedYear!, _selectedMonth!))}'
                          : 'Select Month',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _loadReport,
                ),
              ],
            ),
          ),
          // Report Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _reportData == null
                    ? const Center(child: Text('No data available'))
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Money Operations Card
                            Card(
                              elevation: 4,
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Money Operations',
                                      style: Theme.of(context).textTheme.titleLarge,
                                    ),
                                    const SizedBox(height: 16),
                                    _ReportItem(
                                      label: 'Total Buy',
                                      value: '${_reportData!['totalBuy']!.toStringAsFixed(2)} EGP',
                                      color: Colors.red,
                                      icon: Icons.shopping_cart,
                                    ),
                                    const SizedBox(height: 12),
                                    _ReportItem(
                                      label: 'Total Sell',
                                      value: '${_reportData!['totalSell']!.toStringAsFixed(2)} EGP',
                                      color: Colors.green,
                                      icon: Icons.sell,
                                    ),
                                    const SizedBox(height: 12),
                                    _ReportItem(
                                      label: 'Total Incoming',
                                      value: '${_reportData!['totalIncoming']!.toStringAsFixed(2)} EGP',
                                      color: Colors.blue,
                                      icon: Icons.arrow_downward,
                                    ),
                                    const SizedBox(height: 12),
                                    _ReportItem(
                                      label: 'Total Outgoing',
                                      value: '${_reportData!['totalOutgoing']!.toStringAsFixed(2)} EGP',
                                      color: Colors.orange,
                                      icon: Icons.arrow_upward,
                                    ),
                                    const Divider(height: 32),
                                    _ReportItem(
                                      label: 'Money Balance',
                                      value: '${_reportData!['moneyBalance']!.toStringAsFixed(2)} EGP',
                                      color: const Color(Constants.primaryColorValue),
                                      icon: Icons.account_balance_wallet,
                                      isTotal: true,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Gold Operations Card
                            Card(
                              elevation: 4,
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Gold Operations',
                                      style: Theme.of(context).textTheme.titleLarge,
                                    ),
                                    const SizedBox(height: 16),
                                    _ReportItem(
                                      label: 'Gold Buy',
                                      value: '${_reportData!['goldBuy']!.toStringAsFixed(2)} g',
                                      color: Colors.red,
                                      icon: Icons.add_circle,
                                    ),
                                    const SizedBox(height: 12),
                                    _ReportItem(
                                      label: 'Gold Sell',
                                      value: '${_reportData!['goldSell']!.toStringAsFixed(2)} g',
                                      color: Colors.green,
                                      icon: Icons.remove_circle,
                                    ),
                                    const SizedBox(height: 12),
                                    _ReportItem(
                                      label: 'Gold Receive',
                                      value: '${_reportData!['goldReceive']!.toStringAsFixed(2)} g',
                                      color: Colors.purple,
                                      icon: Icons.call_received,
                                    ),
                                    const SizedBox(height: 12),
                                    _ReportItem(
                                      label: 'Gold Transfer',
                                      value: '${_reportData!['goldTransfer']!.toStringAsFixed(2)} g',
                                      color: Colors.teal,
                                      icon: Icons.call_made,
                                    ),
                                    const Divider(height: 32),
                                    _ReportItem(
                                      label: 'Gold Balance',
                                      value: '${_reportData!['goldBalance']!.toStringAsFixed(2)} g',
                                      color: const Color(Constants.goldColorValue),
                                      icon: Icons.eco,
                                      isTotal: true,
                                    ),
                                  ],
                                ),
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
}

/// Report Item Widget
class _ReportItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final bool isTotal;

  const _ReportItem({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: isTotal ? color.withOpacity(0.1) : Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: isTotal ? Border.all(color: color, width: 2) : null,
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isTotal ? 18 : 16,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 18 : 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

