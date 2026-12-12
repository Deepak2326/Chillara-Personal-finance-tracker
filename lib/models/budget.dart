/// Monthly overall budget (Phase 1 — single budget)
class Budget {
  final String id;
  final String userId;
  final double limitAmount;
  final int month; // 1–12
  final int year;
  final DateTime createdAt;
  final String? categoryId;

  const Budget({
    required this.id,
    required this.userId,
    required this.limitAmount,
    required this.month,
    required this.year,
    required this.createdAt,
    this.categoryId,
  });

  factory Budget.fromJson(Map<String, dynamic> json) => Budget(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        limitAmount: (json['limit_amount'] as num).toDouble(),
        month: json['month'] as int,
        year: json['year'] as int,
        createdAt: DateTime.parse(json['created_at'] as String),
        categoryId: json['category_id'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'limit_amount': limitAmount,
        'month': month,
        'year': year,
        'created_at': createdAt.toIso8601String(),
        'category_id': categoryId,
      };

  bool get isCategoryBudget => categoryId != null;
}

/// Calculated budget status — derived, never stored
class BudgetStatus {
  final Budget budget;
  final double spent;

  const BudgetStatus({required this.budget, required this.spent});

  double get remaining => budget.limitAmount - spent;
  double get utilization => spent / budget.limitAmount;
  bool get isOver => spent > budget.limitAmount;
  bool get isWarning => utilization >= 0.7 && !isOver;
  bool get isDanger => utilization >= 0.9 && !isOver;
}
