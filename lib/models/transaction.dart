import 'category.dart';

enum PaymentMethod { cash, upi, debitCard, creditCard, bankTransfer, wallet }

extension PaymentMethodLabel on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.upi:
        return 'UPI';
      case PaymentMethod.debitCard:
        return 'Debit Card';
      case PaymentMethod.creditCard:
        return 'Credit Card';
      case PaymentMethod.bankTransfer:
        return 'Bank Transfer';
      case PaymentMethod.wallet:
        return 'Wallet';
    }
  }

  static PaymentMethod fromString(String s) {
    return PaymentMethod.values.firstWhere(
      (e) => e.apiValue == s || e.name == s,
      orElse: () => PaymentMethod.cash,
    );
  }

  String get apiValue {
    switch (this) {
      case PaymentMethod.debitCard:
        return 'debit_card';
      case PaymentMethod.creditCard:
        return 'credit_card';
      case PaymentMethod.bankTransfer:
        return 'bank_transfer';
      default:
        return name;
    }
  }
}

/// Core transaction model — source of truth for all money movement
class Transaction {
  final String id;
  final String userId;
  final TransactionType type; // expense | income | refund | transfer
  final double amount;
  final String categoryId;
  final String? merchant;
  final String? note;
  final PaymentMethod paymentMethod;
  final DateTime date;
  final String source; // manual | voice | notification
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Transaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.categoryId,
    this.merchant,
    this.note,
    required this.paymentMethod,
    required this.date,
    this.source = 'manual',
    required this.createdAt,
    this.updatedAt,
  });

  // ── Serialization ─────────────────────────────────────────

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      type: TransactionType.values.firstWhere(
        (e) => e.name == (json['transaction_type'] ?? json['type']),
        orElse: () => TransactionType.expense,
      ),
      amount: (json['amount'] as num).toDouble(),
      categoryId: (json['category_id'] ?? '') as String,
      merchant: json['merchant'] as String?,
      note: (json['description'] ?? json['note']) as String?,
      paymentMethod: PaymentMethodLabel.fromString(
          json['payment_method'] as String? ?? 'cash'),
      date: DateTime.parse((json['transaction_date'] ?? json['date']) as String),
      source: json['source'] as String? ?? 'manual',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        // The authenticated backend derives the user from the bearer token.
        'transaction_type': type.name,
        'amount': amount,
        'category_id': categoryId,
        'merchant': merchant,
        'description': note,
        'payment_method': paymentMethod.apiValue,
        'transaction_date': date.toIso8601String().split('T').first,
        'source': source,
      };

  Transaction copyWith({
    String? id,
    String? userId,
    TransactionType? type,
    double? amount,
    String? categoryId,
    String? merchant,
    String? note,
    PaymentMethod? paymentMethod,
    DateTime? date,
    String? source,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      merchant: merchant ?? this.merchant,
      note: note ?? this.note,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      date: date ?? this.date,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // ── Helpers ───────────────────────────────────────────────

  bool get isExpense => type == TransactionType.expense;
  bool get isIncome => type == TransactionType.income;
  bool get isRefund => type == TransactionType.refund;
  bool get isTransfer => type == TransactionType.transfer;

  /// Amount signed: income = positive, expense = negative
  double get signedAmount => isExpense ? -amount : isTransfer ? 0 : amount;
}
