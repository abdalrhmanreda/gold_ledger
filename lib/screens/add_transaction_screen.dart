import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/transaction.dart';
import '../cubit/transaction_cubit.dart';
import '../utils/constants.dart';

/// Add Transaction Screen
/// Form to add new transactions to the system
class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerNameController = TextEditingController();
  final _goldAmountController = TextEditingController();
  final _pricePerGramController = TextEditingController();
  final _totalAmountController = TextEditingController();

  String _selectedOperationType = Constants.operationTypes[0];
  String _selectedGoldType = Constants.defaultGoldType;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _goldAmountController.addListener(_calculateTotal);
    _pricePerGramController.addListener(_calculateTotal);
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _goldAmountController.dispose();
    _pricePerGramController.dispose();
    _totalAmountController.dispose();
    super.dispose();
  }

  /// Calculate total amount automatically
  void _calculateTotal() {
    final goldAmount = double.tryParse(_goldAmountController.text) ?? 0.0;
    final pricePerGram = double.tryParse(_pricePerGramController.text) ?? 0.0;
    final total = goldAmount * pricePerGram;
    _totalAmountController.text = total.toStringAsFixed(2);
  }

  /// Select date
  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  /// Save transaction
  void _saveTransaction() {
    if (_formKey.currentState!.validate()) {
      final transaction = Transaction(
        customerName: _customerNameController.text.trim(),
        operationType: _selectedOperationType,
        goldAmount: double.parse(_goldAmountController.text),
        goldType: _selectedGoldType,
        pricePerGram: double.parse(_pricePerGramController.text),
        totalAmount: double.parse(_totalAmountController.text),
        date: _selectedDate,
      );

      context.read<TransactionCubit>().addTransaction(transaction);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('add_transaction_title'.tr())),
      body: BlocListener<TransactionCubit, TransactionState>(
        listener: (context, state) {
          if (state is TransactionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('transaction_saved'.tr()),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pop();
          } else if (state is TransactionError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'transaction_error'.tr(namedArgs: {'error': state.message}),
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Customer Name
                TextFormField(
                  controller: _customerNameController,
                  decoration: InputDecoration(
                    labelText: 'customer_name'.tr(),
                    prefixIcon: const Icon(Icons.person),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'enter_customer_name'.tr();
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Operation Type
                DropdownButtonFormField<String>(
                  value: _selectedOperationType,
                  decoration: InputDecoration(
                    labelText: 'operation_type'.tr(),
                    prefixIcon: const Icon(Icons.swap_horiz),
                    border: const OutlineInputBorder(),
                  ),
                  items: Constants.operationTypes.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text('operation_types.${type.toLowerCase()}'.tr()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedOperationType = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                // Gold Amount
                TextFormField(
                  controller: _goldAmountController,
                  decoration: InputDecoration(
                    labelText: 'gold_amount'.tr(),
                    prefixIcon: const Icon(Icons.scale),
                    border: const OutlineInputBorder(),
                    suffixText: 'grams'.tr(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'enter_gold_amount'.tr();
                    }
                    if (double.tryParse(value) == null ||
                        double.parse(value) <= 0) {
                      return 'valid_amount'.tr();
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Gold Type (Karat)
                DropdownButtonFormField<String>(
                  value: _selectedGoldType,
                  decoration: InputDecoration(
                    labelText: 'gold_type'.tr(),
                    prefixIcon: const Icon(Icons.star),
                    border: const OutlineInputBorder(),
                  ),
                  items: Constants.goldTypes.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text('gold_karat'.tr(namedArgs: {'karat': type})),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedGoldType = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                // Price per Gram
                TextFormField(
                  controller: _pricePerGramController,
                  decoration: InputDecoration(
                    labelText: 'price_per_gram'.tr(),
                    prefixIcon: const Icon(Icons.attach_money),
                    border: const OutlineInputBorder(),
                    suffixText: 'egp'.tr(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'enter_price_per_gram'.tr();
                    }
                    if (double.tryParse(value) == null ||
                        double.parse(value) <= 0) {
                      return 'valid_price'.tr();
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Total Amount (Auto-calculated)
                TextFormField(
                  controller: _totalAmountController,
                  decoration: InputDecoration(
                    labelText: 'total_amount'.tr(),
                    prefixIcon: const Icon(Icons.calculate),
                    border: const OutlineInputBorder(),
                    suffixText: 'egp'.tr(),
                    enabled: false,
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                // Date Selection
                InkWell(
                  onTap: _selectDate,
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'date'.tr(),
                      prefixIcon: const Icon(Icons.calendar_today),
                      border: const OutlineInputBorder(),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // Save Button
                BlocBuilder<TransactionCubit, TransactionState>(
                  builder: (context, state) {
                    final isLoading = state is TransactionLoading;
                    return ElevatedButton(
                      onPressed: isLoading ? null : _saveTransaction,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              'save_transaction'.tr(),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
