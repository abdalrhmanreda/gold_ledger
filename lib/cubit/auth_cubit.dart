import 'package:flutter_bloc/flutter_bloc.dart';
import '../database/database_helper.dart';

/// Authentication Cubit states
abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {}

class AuthFailure extends AuthState {
  final String message;
  AuthFailure(this.message);
}

/// Authentication Cubit
/// Handles user login and authentication
class AuthCubit extends Cubit<AuthState> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  AuthCubit() : super(AuthInitial());

  /// Login user with username and password
  Future<void> login(String username, String password) async {
    emit(AuthLoading());
    try {
      final isValid = await _dbHelper.verifyUser(username, password);
      if (isValid) {
        emit(AuthSuccess());
      } else {
        emit(AuthFailure('Invalid username or password'));
      }
    } catch (e) {
      emit(AuthFailure('Error: ${e.toString()}'));
    }
  }

  /// Update password (verify old password first)
  Future<void> updatePassword(
    String username,
    String oldPassword,
    String newPassword,
  ) async {
    emit(AuthLoading());
    try {
      // Verify old password first
      final isValid = await _dbHelper.verifyUser(username, oldPassword);
      if (!isValid) {
        emit(AuthFailure('Old password is incorrect'));
        return;
      }
      
      // Update password
      await _dbHelper.updatePassword(username, newPassword);
      emit(AuthSuccess());
    } catch (e) {
      emit(AuthFailure('Error updating password: ${e.toString()}'));
    }
  }

  /// Logout
  void logout() {
    emit(AuthInitial());
  }
}

