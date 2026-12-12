import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// ── Table definitions ─────────────────────────────────────────

class TransactionsTable extends Table {
  @override
  String get tableName => 'transactions';

  TextColumn get id => text()();
  TextColumn get userId => text().named('user_id')();
  TextColumn get type => text()(); // expense | income | transfer
  RealColumn get amount => real()();
  TextColumn get categoryId => text().named('category_id')();
  TextColumn get merchant => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get paymentMethod =>
      text().named('payment_method').withDefault(const Constant('cash'))();
  DateTimeColumn get date => dateTime()();
  TextColumn get source =>
      text().withDefault(const Constant('manual'))();
  DateTimeColumn get createdAt => dateTime().named('created_at')();
  DateTimeColumn get updatedAt =>
      dateTime().named('updated_at').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class BudgetsTable extends Table {
  @override
  String get tableName => 'budgets';

  TextColumn get id => text()();
  TextColumn get userId => text().named('user_id')();
  RealColumn get limitAmount => real().named('limit_amount')();
  IntColumn get month => integer()();
  IntColumn get year => integer()();
  DateTimeColumn get createdAt => dateTime().named('created_at')();

  @override
  Set<Column> get primaryKey => {id};
}

class PreferencesTable extends Table {
  @override
  String get tableName => 'preferences';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

// ── Database class ────────────────────────────────────────────

@DriftDatabase(tables: [TransactionsTable, BudgetsTable, PreferencesTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'chillara_db');
  }

  // ── Transactions ─────────────────────────────────────────

  Future<List<TransactionsTableData>> getAllTransactions(
      String userId) {
    return (select(transactionsTable)
          ..where((t) => t.userId.equals(userId))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
  }

  Stream<List<TransactionsTableData>> watchAllTransactions(
      String userId) {
    return (select(transactionsTable)
          ..where((t) => t.userId.equals(userId))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch();
  }

  Future<void> insertTransaction(TransactionsTableCompanion entry) =>
      into(transactionsTable).insert(entry);

  Future<void> updateTransaction(TransactionsTableCompanion entry) =>
      (update(transactionsTable)
            ..where((t) => t.id.equals(entry.id.value)))
          .write(entry);

  Future<void> deleteTransaction(String id) =>
      (delete(transactionsTable)
            ..where((t) => t.id.equals(id)))
          .go();

  Future<void> deleteAllTransactions(String userId) =>
      (delete(transactionsTable)
            ..where((t) => t.userId.equals(userId)))
          .go();

  // ── Budgets ──────────────────────────────────────────────

  Future<BudgetsTableData?> getBudget(
      String userId, int month, int year) {
    return (select(budgetsTable)
          ..where((b) =>
              b.userId.equals(userId) &
              b.month.equals(month) &
              b.year.equals(year)))
        .getSingleOrNull();
  }

  Stream<BudgetsTableData?> watchBudget(
      String userId, int month, int year) {
    return (select(budgetsTable)
          ..where((b) =>
              b.userId.equals(userId) &
              b.month.equals(month) &
              b.year.equals(year)))
        .watchSingleOrNull();
  }

  Future<void> upsertBudget(BudgetsTableCompanion entry) =>
      into(budgetsTable).insertOnConflictUpdate(entry);

  Future<void> deleteBudget(String userId, int month, int year) =>
      (delete(budgetsTable)
            ..where((b) =>
                b.userId.equals(userId) &
                b.month.equals(month) &
                b.year.equals(year)))
          .go();

  Future<List<BudgetsTableData>> getAllBudgets(String userId) {
    return (select(budgetsTable)
          ..where((b) => b.userId.equals(userId)))
        .get();
  }

  Future<void> deleteAllBudgets(String userId) =>
      (delete(budgetsTable)..where((b) => b.userId.equals(userId))).go();

  // ── Preferences ──────────────────────────────────────────

  Future<String?> getPreference(String key) async {
    final row = await (select(preferencesTable)
          ..where((p) => p.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> setPreference(String key, String value) =>
      into(preferencesTable).insertOnConflictUpdate(
        PreferencesTableCompanion.insert(key: key, value: value),
      );

  Future<Map<String, String>> getAllPreferencesForUser(String uid) async {
    final prefix = 'category_budgets_$uid';
    final rows = await (select(preferencesTable)
          ..where((p) => p.key.like('$prefix%')))
        .get();
    return {for (final row in rows) row.key: row.value};
  }
}
