import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../cubit/transaction_cubit.dart';
import '../utils/constants.dart';
import '../utils/export_helper.dart';

/// Transactions List Screen
/// Shows all transactions with filtering options
class TransactionsListScreen extends StatefulWidget {
  const TransactionsListScreen({super.key});

  @override
  State<TransactionsListScreen> createState() => _TransactionsListScreenState();
}

class _TransactionsListScreenState extends State<TransactionsListScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  int? _selectedYear;
  int? _selectedMonth;
  String? _selectedOperationType;
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    context.read<TransactionCubit>().loadTransactions();
  }

  void _applyFilters() {
    context.read<TransactionCubit>().loadTransactionsWithFilters(
          startDate: _startDate,
          endDate: _endDate,
          year: _selectedYear,
          month: _selectedMonth,
          operationType: _selectedOperationType,
        );
  }

  void _clearFilters() {
    setState(() {
      _startDate = null;
      _endDate = null;
      _selectedYear = null;
      _selectedMonth = null;
      _selectedOperationType = null;
    });
    context.read<TransactionCubit>().loadTransactions();
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
        _selectedYear = null;
        _selectedMonth = null;
      });
      _applyFilters();
    }
  }

  Future<void> _selectMonth() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedYear != null && _selectedMonth != null
          ? DateTime(_selectedYear!, _selectedMonth!)
          : now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Select Month',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            datePickerTheme: DatePickerThemeData(
              headerHelpStyle: const TextStyle(color: Colors.white),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedYear = picked.year;
        _selectedMonth = picked.month;
        _startDate = null;
        _endDate = null;
      });
      _applyFilters();
    }
  }

  void _exportToCSV(List<Transaction> transactions) async {
    try {
      final csv = await ExportHelper.exportToCSV(transactions);
      // In a real app, you would save this to a file
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('CSV data prepared (in production, this would save to file)'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error exporting: $e')),
      );
    }
  }

  void _exportToPDF(List<Transaction> transactions) async {
    try {
      await ExportHelper.exportToPDF(transactions);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error exporting: $e')),
      );
    }
  }

  double _calculateTotal(List<Transaction> transactions) {
    return transactions.fold(0.0, (sum, t) => sum + t.totalAmount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          IconButton(
            icon: Icon(_showFilters ? Icons.filter_alt : Icons.filter_alt_outlined),
            onPressed: () {
              setState(() {
                _showFilters = !_showFilters;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filters Panel
          if (_showFilters)
            Container(
              padding: const EdgeInsets.all(16.0),
              color: Colors.grey[200],
              child: Column(
                children: [
                  // Date Range Filter
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _selectDateRange,
                          icon: const Icon(Icons.date_range),
                          label: Text(
                            _startDate != null && _endDate != null
                                ? '${DateFormat('dd/MM/yyyy').format(_startDate!)} - ${DateFormat('dd/MM/yyyy').format(_endDate!)}'
                                : 'Select Date Range',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _selectMonth,
                          icon: const Icon(Icons.calendar_month),
                          label: Text(
                            _selectedYear != null && _selectedMonth != null
                                ? '${_selectedMonth}/${_selectedYear}'
                                : 'Select Month',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Operation Type Filter
                  DropdownButtonFormField<String>(
                    value: _selectedOperationType,
                    decoration: const InputDecoration(
                      labelText: 'Filter by Operation Type',
                      prefixIcon: Icon(Icons.filter_list),
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('All Types'),
                      ),
                      ...Constants.operationTypes.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedOperationType = value;
                      });
                      _applyFilters();
                    },
                  ),
                  const SizedBox(height: 8),
                  // Clear Filters Button
                  OutlinedButton(
                    onPressed: _clearFilters,
                    child: const Text('Clear Filters'),
                  ),
                ],
              ),
            ),
          // Transactions List
          Expanded(
            child: BlocBuilder<TransactionCubit, TransactionState>(
              builder: (context, state) {
                if (state is TransactionLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is TransactionError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(state.message),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            context.read<TransactionCubit>().loadTransactions();
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (state is TransactionLoaded) {
                  final transactions = state.transactions;

                  if (transactions.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.inbox, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          Text(
                            'No transactions found',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                    );
                  }

                  final total = _calculateTotal(transactions);

                  return Column(
                    children: [
                      // Export Buttons
                      Container(
                        padding: const EdgeInsets.all(8.0),
                        color: Colors.grey[100],
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => _exportToCSV(transactions),
                              icon: const Icon(Icons.file_download),
                              label: const Text('Export CSV'),
                            ),
                            ElevatedButton.icon(
                              onPressed: () => _exportToPDF(transactions),
                              icon: const Icon(Icons.picture_as_pdf),
                              label: const Text('Export PDF'),
                            ),
                          ],
                        ),
                      ),
                      // Transactions List
                      Expanded(
                        child: ListView.builder(
                          itemCount: transactions.length,
                          itemBuilder: (context, index) {
                            final transaction = transactions[index];
                            return _TransactionCard(transaction: transaction);
                          },
                        ),
                      ),
                      // Total Footer
                      Container(
                        padding: const EdgeInsets.all(16.0),
                        color: const Color(Constants.primaryColorValue),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total: ${transactions.length} transactions',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Total Amount: ${total.toStringAsFixed(2)} EGP',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }

                return const Center(child: CircularProgressIndicator());
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Transaction Card Widget
class _TransactionCard extends StatelessWidget {
  final Transaction transaction;

  const _TransactionCard({required this.transaction});

  Color _getOperationColor(String operationType) {
    switch (operationType) {
      case 'Buy':
        return Colors.red;
      case 'Sell':
        return Colors.green;
      case 'Incoming':
        return Colors.blue;
      case 'Outgoing':
        return Colors.orange;
      case 'Receive':
        return Colors.purple;
      case 'Transfer':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    transaction.customerName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getOperationColor(transaction.operationType),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    transaction.operationType,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _InfoItem(
                    icon: Icons.scale,
                    label: 'Gold',
                    value: '${transaction.goldAmount.toStringAsFixed(2)} g',
                  ),
                ),
                Expanded(
                  child: _InfoItem(
                    icon: Icons.star,
                    label: 'Karat',
                    value: transaction.goldType,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _InfoItem(
                    icon: Icons.attach_money,
                    label: 'Price/g',
                    value: '${transaction.pricePerGram.toStringAsFixed(2)} EGP',
                  ),
                ),
                Expanded(
                  child: _InfoItem(
                    icon: Icons.account_balance_wallet,
                    label: 'Total',
                    value: '${transaction.totalAmount.toStringAsFixed(2)} EGP',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  DateFormat('dd/MM/yyyy HH:mm').format(transaction.date),
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Info Item Widget
class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

