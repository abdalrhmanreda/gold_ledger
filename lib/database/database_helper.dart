import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:path/path.dart';
import '../models/transaction.dart';
import '../models/user.dart';

/// Database Helper class
/// Manages SQLite database operations for GoldLedger app
class DatabaseHelper {
  // Singleton pattern
  static final DatabaseHelper instance = DatabaseHelper._init();
  static sqflite.Database? _database;

  DatabaseHelper._init();

  /// Get database instance (create if not exists)
  Future<sqflite.Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gold_ledger.db');
    return _database!;
  }

  /// Initialize database and create tables
  Future<sqflite.Database> _initDB(String filePath) async {
    final dbPath = await sqflite.getDatabasesPath();
    final path = join(dbPath, filePath);

    return await sqflite.openDatabase(path, version: 1, onCreate: _createDB);
  }

  /// Create database tables
  Future<void> _createDB(sqflite.Database db, int version) async {
    // Create transactions table
    await db.execute(
      'CREATE TABLE transactions (id INTEGER PRIMARY KEY AUTOINCREMENT, customer_name TEXT NOT NULL, operation_type TEXT NOT NULL, gold_amount REAL NOT NULL, gold_type TEXT NOT NULL, price_per_gram REAL NOT NULL, total_amount REAL NOT NULL, date TEXT NOT NULL)',
    );

    // Create users table
    await db.execute('''
      CREATE TABLE users (
        username TEXT PRIMARY KEY,
        password TEXT NOT NULL
      )
    ''');

    // Insert default user
    await db.insert('users', {
      'username': 'karemMohamedZaglo',
      'password': 'sqllite20252026',
    });
  }

  // ========== TRANSACTION METHODS ==========

  /// Insert a new transaction
  Future<int> insertTransaction(Transaction transaction) async {
    final db = await database;
    return await db.insert('transactions', transaction.toMap());
  }

  /// Get all transactions
  Future<List<Transaction>> getAllTransactions() async {
    final db = await database;
    final result = await db.query('transactions', orderBy: 'date DESC');
    return result.map((map) => Transaction.fromMap(map)).toList();
  }

  /// Get transactions by date range
  Future<List<Transaction>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await database;
    final result = await db.query(
      'transactions',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startDate.toIso8601String(), endDate.toIso8601String()],
      orderBy: 'date DESC',
    );
    return result.map((map) => Transaction.fromMap(map)).toList();
  }

  /// Get transactions by month and year
  Future<List<Transaction>> getTransactionsByMonth(int year, int month) async {
    final db = await database;
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 0, 23, 59, 59);

    final result = await db.query(
      'transactions',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startDate.toIso8601String(), endDate.toIso8601String()],
      orderBy: 'date DESC',
    );
    return result.map((map) => Transaction.fromMap(map)).toList();
  }

  /// Get transactions by operation type
  Future<List<Transaction>> getTransactionsByOperationType(
    String operationType,
  ) async {
    final db = await database;
    final result = await db.query(
      'transactions',
      where: 'operation_type = ?',
      whereArgs: [operationType],
      orderBy: 'date DESC',
    );
    return result.map((map) => Transaction.fromMap(map)).toList();
  }

  /// Get today's transactions
  Future<List<Transaction>> getTodayTransactions() async {
    final db = await database;
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);

    final result = await db.query(
      'transactions',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startOfDay.toIso8601String(), endOfDay.toIso8601String()],
      orderBy: 'date DESC',
    );
    return result.map((map) => Transaction.fromMap(map)).toList();
  }

  /// Get transactions with filters
  Future<List<Transaction>> getTransactionsWithFilters({
    DateTime? startDate,
    DateTime? endDate,
    int? year,
    int? month,
    String? operationType,
  }) async {
    final db = await database;
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (year != null && month != null) {
      final start = DateTime(year, month, 1);
      final end = DateTime(year, month + 1, 0, 23, 59, 59);
      whereClause = 'date >= ? AND date <= ?';
      whereArgs = [start.toIso8601String(), end.toIso8601String()];
    } else if (startDate != null && endDate != null) {
      whereClause = 'date >= ? AND date <= ?';
      whereArgs = [startDate.toIso8601String(), endDate.toIso8601String()];
    }

    if (operationType != null && operationType.isNotEmpty) {
      if (whereClause.isNotEmpty) {
        whereClause += ' AND operation_type = ?';
      } else {
        whereClause = 'operation_type = ?';
      }
      whereArgs.add(operationType);
    }

    final result = await db.query(
      'transactions',
      where: whereClause.isNotEmpty ? whereClause : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'date DESC',
    );
    return result.map((map) => Transaction.fromMap(map)).toList();
  }

  /// Update a transaction
  Future<int> updateTransaction(Transaction transaction) async {
    final db = await database;
    return await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  /// Delete a transaction
  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // ========== USER METHODS ==========

  /// Verify user credentials
  Future<bool> verifyUser(String username, String password) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return result.isNotEmpty;
  }

  /// Update user password
  Future<int> updatePassword(String username, String newPassword) async {
    final db = await database;
    return await db.update(
      'users',
      {'password': newPassword},
      where: 'username = ?',
      whereArgs: [username],
    );
  }

  // ========== CALCULATION METHODS ==========

  /// Calculate total money balance
  /// Formula: Buy - Sell + Incoming - Outgoing
  Future<double> calculateMoneyBalance({
    DateTime? startDate,
    DateTime? endDate,
    int? year,
    int? month,
  }) async {
    final transactions = await getTransactionsWithFilters(
      startDate: startDate,
      endDate: endDate,
      year: year,
      month: month,
    );

    double balance = 0.0;
    for (var transaction in transactions) {
      switch (transaction.operationType) {
        case 'Buy':
          balance -= transaction.totalAmount;
          break;
        case 'Sell':
          balance += transaction.totalAmount;
          break;
        case 'Incoming':
          balance += transaction.totalAmount;
          break;
        case 'Outgoing':
          balance -= transaction.totalAmount;
          break;
      }
    }
    return balance;
  }

  /// Calculate total gold balance
  /// Formula: Buy - Sell + Receive - Transfer
  Future<double> calculateGoldBalance({
    DateTime? startDate,
    DateTime? endDate,
    int? year,
    int? month,
  }) async {
    final transactions = await getTransactionsWithFilters(
      startDate: startDate,
      endDate: endDate,
      year: year,
      month: month,
    );

    double balance = 0.0;
    for (var transaction in transactions) {
      switch (transaction.operationType) {
        case 'Buy':
          balance += transaction.goldAmount;
          break;
        case 'Sell':
          balance -= transaction.goldAmount;
          break;
        case 'Receive':
          balance += transaction.goldAmount;
          break;
        case 'Transfer':
          balance -= transaction.goldAmount;
          break;
      }
    }
    return balance;
  }

  /// Get monthly report statistics
  Future<Map<String, double>> getMonthlyReport(int year, int month) async {
    final transactions = await getTransactionsByMonth(year, month);

    double totalBuy = 0.0;
    double totalSell = 0.0;
    double totalIncoming = 0.0;
    double totalOutgoing = 0.0;
    double goldBuy = 0.0;
    double goldSell = 0.0;
    double goldReceive = 0.0;
    double goldTransfer = 0.0;

    for (var transaction in transactions) {
      switch (transaction.operationType) {
        case 'Buy':
          totalBuy += transaction.totalAmount;
          goldBuy += transaction.goldAmount;
          break;
        case 'Sell':
          totalSell += transaction.totalAmount;
          goldSell += transaction.goldAmount;
          break;
        case 'Incoming':
          totalIncoming += transaction.totalAmount;
          break;
        case 'Outgoing':
          totalOutgoing += transaction.totalAmount;
          break;
        case 'Receive':
          goldReceive += transaction.goldAmount;
          break;
        case 'Transfer':
          goldTransfer += transaction.goldAmount;
          break;
      }
    }

    final moneyBalance = totalBuy - totalSell + totalIncoming - totalOutgoing;
    final goldBalance = goldBuy - goldSell + goldReceive - goldTransfer;

    return {
      'totalBuy': totalBuy,
      'totalSell': totalSell,
      'totalIncoming': totalIncoming,
      'totalOutgoing': totalOutgoing,
      'moneyBalance': moneyBalance,
      'goldBalance': goldBalance,
      'goldBuy': goldBuy,
      'goldSell': goldSell,
      'goldReceive': goldReceive,
      'goldTransfer': goldTransfer,
    };
  }

  /// Close database connection
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
