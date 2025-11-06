import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/transaction.dart';
import '../database/database_helper.dart';
import '../utils/notification_helper.dart';

/// Transaction Cubit states
abstract class TransactionState {}

class TransactionInitial extends TransactionState {}

class TransactionLoading extends TransactionState {}

class TransactionLoaded extends TransactionState {
  final List<Transaction> transactions;
  TransactionLoaded(this.transactions);
}

class TransactionError extends TransactionState {
  final String message;
  TransactionError(this.message);
}

class TransactionSuccess extends TransactionState {
  final String message;
  TransactionSuccess(this.message);
}

/// Transaction Cubit
/// Manages transaction operations (CRUD)
class TransactionCubit extends Cubit<TransactionState> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  TransactionCubit() : super(TransactionInitial()) {
    loadTransactions();
  }

  /// Load all transactions
  Future<void> loadTransactions() async {
    emit(TransactionLoading());
    try {
      final transactions = await _dbHelper.getAllTransactions();
      emit(TransactionLoaded(transactions));
    } catch (e) {
      emit(TransactionError('Error loading transactions: ${e.toString()}'));
    }
  }

  /// Add new transaction
  Future<void> addTransaction(Transaction transaction) async {
    try {
      await _dbHelper.insertTransaction(transaction);
      await NotificationHelper.showTransactionNotification(
        'Transaction added successfully: ${transaction.operationType}',
      );
      emit(TransactionSuccess('Transaction added successfully'));
      await loadTransactions();
    } catch (e) {
      emit(TransactionError('Error adding transaction: ${e.toString()}'));
    }
  }

  /// Update transaction
  Future<void> updateTransaction(Transaction transaction) async {
    try {
      await _dbHelper.updateTransaction(transaction);
      await NotificationHelper.showTransactionNotification(
        'Transaction updated successfully',
      );
      emit(TransactionSuccess('Transaction updated successfully'));
      await loadTransactions();
    } catch (e) {
      emit(TransactionError('Error updating transaction: ${e.toString()}'));
    }
  }

  /// Delete transaction
  Future<void> deleteTransaction(int id) async {
    try {
      await _dbHelper.deleteTransaction(id);
      await NotificationHelper.showTransactionNotification(
        'Transaction deleted successfully',
      );
      emit(TransactionSuccess('Transaction deleted successfully'));
      await loadTransactions();
    } catch (e) {
      emit(TransactionError('Error deleting transaction: ${e.toString()}'));
    }
  }

  /// Load transactions with filters
  Future<void> loadTransactionsWithFilters({
    DateTime? startDate,
    DateTime? endDate,
    int? year,
    int? month,
    String? operationType,
  }) async {
    emit(TransactionLoading());
    try {
      final transactions = await _dbHelper.getTransactionsWithFilters(
        startDate: startDate,
        endDate: endDate,
        year: year,
        month: month,
        operationType: operationType,
      );
      emit(TransactionLoaded(transactions));
    } catch (e) {
      emit(TransactionError('Error loading transactions: ${e.toString()}'));
    }
  }

  /// Get today's transactions
  Future<List<Transaction>> getTodayTransactions() async {
    try {
      return await _dbHelper.getTodayTransactions();
    } catch (e) {
      emit(TransactionError('Error loading today\'s transactions: ${e.toString()}'));
      return [];
    }
  }
}

