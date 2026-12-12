import 'package:drift/drift.dart' hide Column;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/local/app_database.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import 'auth_provider.dart';
import 'database_provider.dart';
import 'sync_provider.dart';

// ── Stream of all transactions from SQLite ─────────────────────
final transactionsStreamProvider =
    StreamProvider<List<Transaction>>((ref) {
  final db = ref.watch(databaseProvider);
  final user = ref.watch(currentUserProvider);
  final uid = user?.uid ?? 'local';

  return db.watchAllTransactions(uid).map(
        (rows) => rows.map(_rowToTransaction).toList(),
      );
});

// ── Snapshot list (for providers that need a plain List) ───────
final transactionsProvider = Provider<List<Transaction>>((ref) {
  return ref
      .watch(transactionsStreamProvider)
      .maybeWhen(data: (t) => t, orElse: () => []);
});

// ── CRUD notifier ─────────────────────────────────────────────
class TransactionsNotifier extends StateNotifier<AsyncValue<void>> {
  final AppDatabase _db;
  final Ref _ref;
  final _uuid = const Uuid();

  TransactionsNotifier(this._db, this._ref)
      : super(const AsyncValue.data(null));

  String get _uid =>
      _ref.read(currentUserProvider)?.uid ?? 'local';

  Future<void> add(Transaction t) async {
    await _db.insertTransaction(_toCompanion(t));
    if (_uid != 'local') {
      await _ref.read(syncServiceProvider).pushTransaction(t);
    }
  }

  Future<void> update(Transaction t) async {
    await _db.updateTransaction(_toCompanion(t));
    if (_uid != 'local') {
      await _ref.read(syncServiceProvider).pushTransaction(t);
    }
  }

  Future<void> delete(String id) async {
    await _db.deleteTransaction(id);
    if (_uid != 'local') {
      await _ref.read(syncServiceProvider).deleteTransaction(_uid, id);
    }
  }

  Future<void> deleteAll() async {
    await _db.deleteAllTransactions(_uid);
    if (_uid != 'local') {
      await _ref.read(syncServiceProvider).deleteAllUserData(_uid);
    }
  }

  /// Restore cloud data after login, then seed demo data only if still empty.
  Future<void> syncAndSeedIfEmpty() async {
    if (_uid != 'local') {
      try {
        await _ref.read(syncServiceProvider).syncFromCloud(_uid);
      } catch (_) {
        // Offline or Firestore unavailable — continue with local data.
      }
    }
    await seedIfEmpty();
  }

  /// Seed sample data only when the DB is empty (first launch)
  Future<void> seedIfEmpty() async {
    final existing = await _db.getAllTransactions(_uid);
    if (existing.isNotEmpty) return;

    final now = DateTime.now();
    final samples = [
      Transaction(
        id: _uuid.v4(),
        userId: _uid,
        type: TransactionType.income,
        amount: 60000,
        categoryId: 'salary',
        merchant: 'Employer',
        note: 'Monthly salary',
        paymentMethod: PaymentMethod.bankTransfer,
        date: DateTime(now.year, now.month, 1),
        createdAt: DateTime(now.year, now.month, 1),
      ),
      Transaction(
        id: _uuid.v4(),
        userId: _uid,
        type: TransactionType.expense,
        amount: 15000,
        categoryId: 'rent',
        merchant: 'Landlord',
        note: 'Monthly rent',
        paymentMethod: PaymentMethod.bankTransfer,
        date: DateTime(now.year, now.month, 2),
        createdAt: DateTime(now.year, now.month, 2),
      ),
      Transaction(
        id: _uuid.v4(),
        userId: _uid,
        type: TransactionType.expense,
        amount: 450,
        categoryId: 'food',
        merchant: 'Zomato',
        note: 'Dinner',
        paymentMethod: PaymentMethod.upi,
        date: DateTime(now.year, now.month, now.day - 2),
        createdAt: DateTime(now.year, now.month, now.day - 2),
      ),
      Transaction(
        id: _uuid.v4(),
        userId: _uid,
        type: TransactionType.expense,
        amount: 1200,
        categoryId: 'bills',
        merchant: 'Electricity Board',
        note: 'Electricity bill',
        paymentMethod: PaymentMethod.upi,
        date: DateTime(now.year, now.month, now.day - 1),
        createdAt: DateTime(now.year, now.month, now.day - 1),
      ),
      Transaction(
        id: _uuid.v4(),
        userId: _uid,
        type: TransactionType.expense,
        amount: 350,
        categoryId: 'transport',
        merchant: 'Uber',
        note: 'Cab to office',
        paymentMethod: PaymentMethod.upi,
        date: DateTime(now.year, now.month, now.day),
        createdAt: DateTime(now.year, now.month, now.day),
      ),
    ];

    for (final t in samples) {
      await _db.insertTransaction(_toCompanion(t));
    }
  }

  // ── Conversion helpers ────────────────────────────────────

  TransactionsTableCompanion _toCompanion(Transaction t) =>
      TransactionsTableCompanion(
        id: Value(t.id),
        userId: Value(t.userId),
        type: Value(t.type.name),
        amount: Value(t.amount),
        categoryId: Value(t.categoryId),
        merchant: Value(t.merchant),
        note: Value(t.note),
        paymentMethod: Value(t.paymentMethod.name),
        date: Value(t.date),
        source: Value(t.source),
        createdAt: Value(t.createdAt),
        updatedAt: Value(t.updatedAt),
      );
}

Transaction _rowToTransaction(TransactionsTableData row) =>
    Transaction(
      id: row.id,
      userId: row.userId,
      type: TransactionType.values.firstWhere(
        (e) => e.name == row.type,
        orElse: () => TransactionType.expense,
      ),
      amount: row.amount,
      categoryId: row.categoryId,
      merchant: row.merchant,
      note: row.note,
      paymentMethod: PaymentMethod.values.firstWhere(
        (e) => e.name == row.paymentMethod,
        orElse: () => PaymentMethod.cash,
      ),
      date: row.date,
      source: row.source,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );

final transactionsNotifierProvider =
    StateNotifierProvider<TransactionsNotifier, AsyncValue<void>>(
  (ref) => TransactionsNotifier(
    ref.watch(databaseProvider),
    ref,
  ),
);

// ── Derived providers ─────────────────────────────────────────

final selectedMonthProvider = StateProvider<DateTime>(
  (ref) => DateTime(DateTime.now().year, DateTime.now().month),
);

final monthlyTransactionsProvider = Provider<List<Transaction>>((ref) {
  final month = ref.watch(selectedMonthProvider);
  final all = ref.watch(transactionsProvider);
  return all
      .where((t) =>
          t.date.year == month.year && t.date.month == month.month)
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));
});

final monthlyIncomeProvider = Provider<double>((ref) {
  return ref
      .watch(monthlyTransactionsProvider)
      .where((t) => t.isIncome || t.isRefund)
      .fold(0, (s, t) => s + t.amount);
});

final monthlyExpensesProvider = Provider<double>((ref) {
  return ref
      .watch(monthlyTransactionsProvider)
      .where((t) => t.isExpense)
      .fold(0, (s, t) => s + t.amount);
});

final monthlyBalanceProvider = Provider<double>((ref) =>
    ref.watch(monthlyIncomeProvider) -
    ref.watch(monthlyExpensesProvider));

final expensesByCategoryProvider = Provider<Map<String, double>>((ref) {
  final map = <String, double>{};
  for (final t
      in ref.watch(monthlyTransactionsProvider).where((t) => t.isExpense)) {
    map[t.categoryId] = (map[t.categoryId] ?? 0) + t.amount;
  }
  return map;
});
