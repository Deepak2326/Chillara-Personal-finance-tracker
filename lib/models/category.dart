import 'package:flutter/material.dart';

/// `refund` is deliberately distinct from income. Financial reports add it to
/// the balance, but can still show the user money that was returned separately.
enum TransactionType { expense, income, refund, transfer }

class Category {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final TransactionType type;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
  });
}

/// Built-in default categories — Phase 1 fixed list
class DefaultCategories {
  // ── Expense categories ────────────────────────────────────
  static const List<Category> expenses = [
    Category(
      id: 'food',
      name: 'Food & Dining',
      icon: Icons.restaurant_outlined,
      color: Color(0xFFFF6B6B),
      type: TransactionType.expense,
    ),
    Category(
      id: 'transport',
      name: 'Transport',
      icon: Icons.directions_car_outlined,
      color: Color(0xFF4ECDC4),
      type: TransactionType.expense,
    ),
    Category(
      id: 'shopping',
      name: 'Shopping',
      icon: Icons.shopping_bag_outlined,
      color: Color(0xFFFFBE0B),
      type: TransactionType.expense,
    ),
    Category(
      id: 'bills',
      name: 'Bills & Utilities',
      icon: Icons.receipt_long_outlined,
      color: Color(0xFF9B5DE5),
      type: TransactionType.expense,
    ),
    Category(
      id: 'health',
      name: 'Health',
      icon: Icons.health_and_safety_outlined,
      color: Color(0xFF06D6A0),
      type: TransactionType.expense,
    ),
    Category(
      id: 'entertainment',
      name: 'Entertainment',
      icon: Icons.movie_outlined,
      color: Color(0xFFF72585),
      type: TransactionType.expense,
    ),
    Category(
      id: 'education',
      name: 'Education',
      icon: Icons.school_outlined,
      color: Color(0xFF3A86FF),
      type: TransactionType.expense,
    ),
    Category(
      id: 'rent',
      name: 'Rent & Housing',
      icon: Icons.home_outlined,
      color: Color(0xFFFF9F1C),
      type: TransactionType.expense,
    ),
    Category(
      id: 'groceries',
      name: 'Groceries',
      icon: Icons.local_grocery_store_outlined,
      color: Color(0xFF2EC4B6),
      type: TransactionType.expense,
    ),
    Category(
      id: 'personal',
      name: 'Personal Care',
      icon: Icons.person_outlined,
      color: Color(0xFFE9C46A),
      type: TransactionType.expense,
    ),
    Category(
      id: 'other_expense',
      name: 'Other',
      icon: Icons.more_horiz,
      color: Color(0xFF8D99AE),
      type: TransactionType.expense,
    ),
  ];

  // ── Income categories ─────────────────────────────────────
  static const List<Category> incomes = [
    Category(
      id: 'salary',
      name: 'Salary',
      icon: Icons.account_balance_wallet_outlined,
      color: Color(0xFF06D6A0),
      type: TransactionType.income,
    ),
    Category(
      id: 'freelance',
      name: 'Freelance',
      icon: Icons.work_outline,
      color: Color(0xFF3A86FF),
      type: TransactionType.income,
    ),
    Category(
      id: 'investment',
      name: 'Investment',
      icon: Icons.trending_up_outlined,
      color: Color(0xFFFFBE0B),
      type: TransactionType.income,
    ),
    Category(
      id: 'gift',
      name: 'Gift / Bonus',
      icon: Icons.card_giftcard_outlined,
      color: Color(0xFFF72585),
      type: TransactionType.income,
    ),
    Category(
      id: 'other_income',
      name: 'Other',
      icon: Icons.more_horiz,
      color: Color(0xFF8D99AE),
      type: TransactionType.income,
    ),
  ];

  static const List<Category> refunds = [
    Category(
      id: 'refund',
      name: 'Refund',
      icon: Icons.replay_outlined,
      color: Color(0xFF4ECDC4),
      type: TransactionType.refund,
    ),
  ];

  static List<Category> get all => [...expenses, ...incomes, ...refunds];

  static Category? findById(String id) {
    try {
      return all.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}
