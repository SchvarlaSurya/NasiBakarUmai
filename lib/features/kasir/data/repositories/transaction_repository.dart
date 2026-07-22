import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/database/app_database.dart';
import '../../../../shared/providers/app_providers.dart';

class TransactionRepository {
  TransactionRepository(this._db);

  final AppDatabase _db;

  Stream<List<Transaction>> watchByBranch(int branchId) {
    return (_db.select(_db.transactions)
          ..where((t) => t.branchId.equals(branchId))
          ..orderBy([(t) => OrderingTerm.desc(t.transactionDate)]))
        .watch();
  }

  Stream<List<Transaction>> watchByDateRange({
    required int branchId,
    required DateTime start,
    required DateTime end,
  }) {
    return (_db.select(_db.transactions)
          ..where((t) =>
              t.branchId.equals(branchId) &
              t.transactionDate.isBetweenValues(start, end))
          ..orderBy([(t) => OrderingTerm.desc(t.transactionDate)]))
        .watch();
  }

  Future<Transaction?> getById(int id) {
    return (_db.select(_db.transactions)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<List<TransactionItem>> getItemsByTransactionId(int transactionId) {
    return (_db.select(_db.transactionItems)
          ..where((i) => i.transactionId.equals(transactionId)))
        .get();
  }

  /// Insert transaction with items atomically (transaction/rollback safe).
  /// Returns the new transaction ID.
  Future<int> insertWithItems({
    required TransactionsCompanion transaction,
    required List<TransactionItemsCompanion> items,
  }) async {
    return _db.transaction(() async {
      final transactionId =
          await _db.into(_db.transactions).insert(transaction);

      for (final item in items) {
        await _db.into(_db.transactionItems).insert(
              item.copyWith(transactionId: Value(transactionId)),
            );
      }

      return transactionId;
    });
  }

  Future<int> voidTransaction({
    required int id,
    required int voidedByUserId,
    required String reason,
  }) {
    return (_db.update(_db.transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        isVoided: const Value(true),
        voidReason: Value(reason),
        voidedByUserId: Value(voidedByUserId),
        voidedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return TransactionRepository(db);
});
