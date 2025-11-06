import 'package:flutter_bloc/flutter_bloc.dart';
import '../database/database_helper.dart';

/// Dashboard Cubit states
abstract class DashboardState {}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final int todayTransactionsCount;
  final double totalGoldBalance;
  final double totalMoneyBalance;

  DashboardLoaded({
    required this.todayTransactionsCount,
    required this.totalGoldBalance,
    required this.totalMoneyBalance,
  });
}

class DashboardError extends DashboardState {
  final String message;
  DashboardError(this.message);
}

/// Dashboard Cubit
/// Manages dashboard statistics and calculations
class DashboardCubit extends Cubit<DashboardState> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  DashboardCubit() : super(DashboardInitial()) {
    loadDashboardData();
  }

  /// Load dashboard data
  Future<void> loadDashboardData() async {
    emit(DashboardLoading());
    try {
      // Get today's transactions count
      final todayTransactions = await _dbHelper.getTodayTransactions();
      final todayCount = todayTransactions.length;

      // Calculate balances (all time)
      final goldBalance = await _dbHelper.calculateGoldBalance();
      final moneyBalance = await _dbHelper.calculateMoneyBalance();

      emit(DashboardLoaded(
        todayTransactionsCount: todayCount,
        totalGoldBalance: goldBalance,
        totalMoneyBalance: moneyBalance,
      ));
    } catch (e) {
      emit(DashboardError('Error loading dashboard: ${e.toString()}'));
    }
  }

  /// Refresh dashboard data
  Future<void> refresh() async {
    await loadDashboardData();
  }
}

