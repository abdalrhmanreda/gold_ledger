/// Transaction model class
/// Represents a gold transaction in the system
class Transaction {
  final int? id; // Auto-increment ID
  final String customerName;
  final String operationType; // Buy, Sell, Incoming, Outgoing, Receive, Transfer
  final double goldAmount; // grams
  final String goldType; // "21" or other karat
  final double pricePerGram;
  final double totalAmount;
  final DateTime date;

  Transaction({
    this.id,
    required this.customerName,
    required this.operationType,
    required this.goldAmount,
    required this.goldType,
    required this.pricePerGram,
    required this.totalAmount,
    required this.date,
  });

  /// Convert Transaction to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customer_name': customerName,
      'operation_type': operationType,
      'gold_amount': goldAmount,
      'gold_type': goldType,
      'price_per_gram': pricePerGram,
      'total_amount': totalAmount,
      'date': date.toIso8601String(),
    };
  }

  /// Create Transaction from Map (database result)
  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as int?,
      customerName: map['customer_name'] as String,
      operationType: map['operation_type'] as String,
      goldAmount: (map['gold_amount'] as num).toDouble(),
      goldType: map['gold_type'] as String,
      pricePerGram: (map['price_per_gram'] as num).toDouble(),
      totalAmount: (map['total_amount'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
    );
  }

  /// Create a copy of Transaction with updated fields
  Transaction copyWith({
    int? id,
    String? customerName,
    String? operationType,
    double? goldAmount,
    String? goldType,
    double? pricePerGram,
    double? totalAmount,
    DateTime? date,
  }) {
    return Transaction(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      operationType: operationType ?? this.operationType,
      goldAmount: goldAmount ?? this.goldAmount,
      goldType: goldType ?? this.goldType,
      pricePerGram: pricePerGram ?? this.pricePerGram,
      totalAmount: totalAmount ?? this.totalAmount,
      date: date ?? this.date,
    );
  }
}

