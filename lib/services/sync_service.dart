import 'package:drift/drift.dart' hide Column;

import '../data/local/app_database.dart';
import '../models/budget.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../utils/logger.dart';
import 'cloud_data_service.dart';

/// Keeps local SQLite and Firestore in sync for the logged-in account.
class SyncService {
  final CloudDataService _cloud;
  final AppDatabase _db;

  SyncService(this._cloud, this._db);

  /// Pull cloud data into local SQLite (used after login / reinstall).
  Future<void> syncFromCloud(String uid) async {
    try {
      final results = await Future.wait([
        _cloud.fetchTransactions(uid),
        _cloud.fetchBudgets(uid),
        _cloud.fetchPreferences(uid),
      ]);

      final transactions = results[0] as List<Transaction>;
      final budgets = results[1] as List<Budget>;
      final preferences = results[2] as Map<String, String>;

      await _db.deleteAllTransactions(uid);
      for (final transaction in transactions) {
        await _db.insertTransaction(_transactionToCompanion(transaction));
      }

      await _db.deleteAllBudgets(uid);
      for (final budget in budgets) {
        await _db.upsertBudget(_budgetToCompanion(budget));
      }

      for (final entry in preferences.entries) {
        await _db.setPreference(entry.key, entry.value);
      }

      Logger.info(
        'Restored ${transactions.length} transactions from cloud',
        tag: 'Sync',
      );
    } catch (e, st) {
      Logger.error('Failed to sync from cloud', tag: 'Sync', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Push all local data to cloud (repair / manual backup).
  Future<void> pushAllToCloud(String uid) async {
    try {
      final transactions = await _db.getAllTransactions(uid);
      for (final row in transactions) {
        await _cloud.upsertTransaction(_rowToTransaction(row));
      }

      final budgets = await _db.getAllBudgets(uid);
      for (final row in budgets) {
        await _cloud.upsertBudget(_rowToBudget(row));
      }

      final preferences = await _db.getAllPreferencesForUser(uid);
      for (final entry in preferences.entries) {
        await _cloud.setPreference(uid, entry.key, entry.value);
      }

      Logger.info(
        'Uploaded ${transactions.length} transactions to cloud',
        tag: 'Sync',
      );
    } catch (e, st) {
      Logger.error('Failed to push to cloud', tag: 'Sync', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Full two-way sync: pull cloud first, then push any local-only changes.
  Future<void> fullSync(String uid) async {
    await syncFromCloud(uid);
    await pushAllToCloud(uid);
  }

  Future<void> pushTransaction(Transaction transaction) async {
    try {
      await _cloud.upsertTransaction(transaction);
    } catch (e) {
      Logger.warning('Could not upload transaction ${transaction.id}',
          tag: 'Sync');
    }
  }

  Future<void> pushBudget(Budget budget) async {
    try {
      await _cloud.upsertBudget(budget);
    } catch (e) {
      Logger.warning('Could not upload budget ${budget.id}', tag: 'Sync');
    }
  }

  Future<void> pushPreference(String uid, String key, String value) async {
    try {
      await _cloud.setPreference(uid, key, value);
    } catch (e) {
      Logger.warning('Could not upload preference $key', tag: 'Sync');
    }
  }

  Future<void> deleteTransaction(String uid, String id) async {
    try {
      await _cloud.deleteTransaction(uid, id);
    } catch (e) {
      Logger.warning('Could not delete transaction $id from cloud', tag: 'Sync');
    }
  }

  Future<void> deleteBudget(String uid, String budgetId) async {
    try {
      await _cloud.deleteBudget(uid, budgetId);
    } catch (e) {
      Logger.warning('Could not delete budget $budgetId from cloud', tag: 'Sync');
    }
  }

  Future<void> deleteAllUserData(String uid) async {
    await _cloud.deleteAllUserData(uid);
  }

  TransactionsTableCompanion _transactionToCompanion(Transaction t) =>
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

  BudgetsTableCompanion _budgetToCompanion(Budget b) => BudgetsTableCompanion(
        id: Value(b.id),
        userId: Value(b.userId),
        limitAmount: Value(b.limitAmount),
        month: Value(b.month),
        year: Value(b.year),
        createdAt: Value(b.createdAt),
      );

  Transaction _rowToTransaction(TransactionsTableData row) => Transaction(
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

  Budget _rowToBudget(BudgetsTableData row) => Budget(
        id: row.id,
        userId: row.userId,
        limitAmount: row.limitAmount,
        month: row.month,
        year: row.year,
        createdAt: row.createdAt,
      );
}
