import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import '../models/budget.dart';
import '../models/transaction.dart';
import '../utils/logger.dart';

/// Persists user data in Firebase Firestore, keyed by Firebase Auth UID.
/// Data survives app uninstall — it is restored on the next login.
class CloudDataService {
  final FirebaseFirestore _firestore;

  CloudDataService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _transactions(String uid) =>
      _userDoc(uid).collection('transactions');

  CollectionReference<Map<String, dynamic>> _budgets(String uid) =>
      _userDoc(uid).collection('budgets');

  CollectionReference<Map<String, dynamic>> _preferences(String uid) =>
      _userDoc(uid).collection('preferences');

  // ── Transactions ────────────────────────────────────────────

  Future<List<Transaction>> fetchTransactions(String uid) async {
    final snapshot = await _transactions(uid).get();
    return snapshot.docs
        .map((doc) => Transaction.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
  }

  Future<void> upsertTransaction(Transaction transaction) async {
    await _transactions(transaction.userId).doc(transaction.id).set(
      {
        ...transaction.toJson(),
        'user_id': transaction.userId,
        'type': transaction.type.name,
        'note': transaction.note,
        'date': transaction.date.toIso8601String(),
        'created_at': transaction.createdAt.toIso8601String(),
        if (transaction.updatedAt != null)
          'updated_at': transaction.updatedAt!.toIso8601String(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> deleteTransaction(String uid, String id) async {
    await _transactions(uid).doc(id).delete();
  }

  Future<void> deleteAllTransactions(String uid) async {
    final snapshot = await _transactions(uid).get();
    if (snapshot.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // ── Budgets ─────────────────────────────────────────────────

  Future<List<Budget>> fetchBudgets(String uid) async {
    final snapshot = await _budgets(uid).get();
    return snapshot.docs
        .map((doc) => Budget.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
  }

  Future<void> upsertBudget(Budget budget) async {
    await _budgets(budget.userId).doc(budget.id).set(
      budget.toJson(),
      SetOptions(merge: true),
    );
  }

  Future<void> deleteBudget(String uid, String id) async {
    await _budgets(uid).doc(id).delete();
  }

  Future<void> deleteAllBudgets(String uid) async {
    final snapshot = await _budgets(uid).get();
    if (snapshot.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // ── Preferences (category budgets, etc.) ───────────────────

  Future<Map<String, String>> fetchPreferences(String uid) async {
    final snapshot = await _preferences(uid).get();
    return {
      for (final doc in snapshot.docs)
        doc.id: doc.data()['value'] as String? ?? '',
    };
  }

  Future<void> setPreference(String uid, String key, String value) async {
    await _preferences(uid).doc(key).set({'value': value});
  }

  Future<void> deleteAllPreferences(String uid) async {
    final snapshot = await _preferences(uid).get();
    if (snapshot.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<void> deleteAllUserData(String uid) async {
    await Future.wait([
      deleteAllTransactions(uid),
      deleteAllBudgets(uid),
      deleteAllPreferences(uid),
    ]);
    Logger.info('Deleted all cloud data for user $uid', tag: 'Cloud');
  }
}
