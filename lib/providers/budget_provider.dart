import 'dart:convert';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local/app_database.dart';
import '../models/budget.dart';
import 'auth_provider.dart';
import 'database_provider.dart';
import 'sync_provider.dart';
import 'transactions_provider.dart';

// ── Stream of current month's budget from SQLite ──────────────
final budgetStreamProvider = StreamProvider<Budget?>((ref) {
  final db = ref.watch(databaseProvider);
  final user = ref.watch(currentUserProvider);
  final uid = user?.uid ?? 'local';
  final month = ref.watch(selectedMonthProvider);

  return db
      .watchBudget(uid, month.month, month.year)
      .map((row) => row == null ? null : _rowToBudget(row));
});

// ── Snapshot (plain value) ─────────────────────────────────────
final budgetProvider = Provider<Budget?>((ref) {
  return ref
      .watch(budgetStreamProvider)
      .maybeWhen(data: (b) => b, orElse: () => null);
});

final categoryBudgetsProvider =
    StateNotifierProvider<CategoryBudgetsNotifier, List<Budget>>((ref) {
  final notifier = CategoryBudgetsNotifier(ref.watch(databaseProvider), ref);
  ref.listen(selectedMonthProvider, (_, month) => notifier.load(month));
  return notifier;
});

// ── CRUD notifier ─────────────────────────────────────────────
class BudgetNotifier extends StateNotifier<void> {
  final AppDatabase _db;
  final Ref _ref;

  BudgetNotifier(this._db, this._ref) : super(null);

  String get _uid =>
      _ref.read(currentUserProvider)?.uid ?? 'local';

  Future<void> setBudget(double amount, int month, int year) async {
    final id = 'budget_${_uid}_${year}_$month';
    final budget = Budget(
      id: id,
      userId: _uid,
      limitAmount: amount,
      month: month,
      year: year,
      createdAt: DateTime.now(),
    );
    await _db.upsertBudget(BudgetsTableCompanion(
      id: Value(id),
      userId: Value(_uid),
      limitAmount: Value(amount),
      month: Value(month),
      year: Value(year),
      createdAt: Value(budget.createdAt),
    ));
    if (_uid != 'local') {
      await _ref.read(syncServiceProvider).pushBudget(budget);
    }
  }

  Future<void> clearBudget(int month, int year) async {
    final id = 'budget_${_uid}_${year}_$month';
    await _db.deleteBudget(_uid, month, year);
    if (_uid != 'local') {
      await _ref.read(syncServiceProvider).deleteBudget(_uid, id);
    }
  }

}

class CategoryBudgetsNotifier extends StateNotifier<List<Budget>> {
  CategoryBudgetsNotifier(this._db, this._ref) : super(const []) {
    load(_ref.read(selectedMonthProvider));
  }

  final AppDatabase _db;
  final Ref _ref;

  String get _uid => _ref.read(currentUserProvider)?.uid ?? 'local';
  String _key(DateTime month) =>
      'category_budgets_${_uid}_${month.year}_${month.month}';

  Future<void> load(DateTime month) async {
    final saved = await _db.getPreference(_key(month));
    if (saved == null) {
      state = const [];
      return;
    }
    try {
      state = (jsonDecode(saved) as List<dynamic>)
          .map((item) => Budget.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      state = const [];
    }
  }

  Future<void> setCategoryBudget(
      String categoryId, double amount, int month, int year) async {
    final updated = [...state.where((b) => b.categoryId != categoryId), Budget(
      id: 'category_budget_${_uid}_${year}_${month}_$categoryId',
      userId: _uid,
      categoryId: categoryId,
      limitAmount: amount,
      month: month,
      year: year,
      createdAt: DateTime.now(),
    )]..sort((a, b) => a.categoryId!.compareTo(b.categoryId!));
    state = updated;
    final encoded =
        jsonEncode(updated.map((budget) => budget.toJson()).toList());
    await _db.setPreference(_key(DateTime(year, month)), encoded);
    if (_uid != 'local') {
      await _ref
          .read(syncServiceProvider)
          .pushPreference(_uid, _key(DateTime(year, month)), encoded);
    }
  }

  Future<void> clearCategoryBudget(
      String categoryId, int month, int year) async {
    final updated = state.where((b) => b.categoryId != categoryId).toList();
    state = updated;
    final encoded =
        jsonEncode(updated.map((budget) => budget.toJson()).toList());
    await _db.setPreference(_key(DateTime(year, month)), encoded);
    if (_uid != 'local') {
      await _ref
          .read(syncServiceProvider)
          .pushPreference(_uid, _key(DateTime(year, month)), encoded);
    }
  }
}

Budget _rowToBudget(BudgetsTableData row) => Budget(
      id: row.id,
      userId: row.userId,
      limitAmount: row.limitAmount,
      month: row.month,
      year: row.year,
      createdAt: row.createdAt,
    );

final budgetNotifierProvider =
    StateNotifierProvider<BudgetNotifier, void>(
  (ref) => BudgetNotifier(ref.watch(databaseProvider), ref),
);

// ── Derived: budget status ─────────────────────────────────────
final budgetStatusProvider = Provider<BudgetStatus?>((ref) {
  final budget = ref.watch(budgetProvider);
  if (budget == null) return null;
  final spent = ref
      .watch(transactionsProvider)
      .where((t) =>
          t.isExpense &&
          t.date.year == budget.year &&
          t.date.month == budget.month)
      .fold<double>(0, (s, t) => s + t.amount);
  return BudgetStatus(budget: budget, spent: spent);
});

// ── Weekly spending ────────────────────────────────────────────
final weeklySpendingProvider = Provider<Map<DateTime, double>>((ref) {
  final all = ref.watch(transactionsProvider);
  final today = DateTime.now();
  final map = <DateTime, double>{};
  for (var i = 6; i >= 0; i--) {
    final day =
        DateTime(today.year, today.month, today.day - i);
    map[day] = all
        .where((t) =>
            t.isExpense &&
            t.date.year == day.year &&
            t.date.month == day.month &&
            t.date.day == day.day)
        .fold<double>(0, (s, t) => s + t.amount);
  }
  return map;
});

// ── Savings rate ───────────────────────────────────────────────
final savingsRateProvider = Provider<double>((ref) {
  final income = ref.watch(monthlyIncomeProvider);
  final expenses = ref.watch(monthlyExpensesProvider);
  if (income == 0) return 0;
  return ((income - expenses) / income * 100).clamp(0, 100);
});
