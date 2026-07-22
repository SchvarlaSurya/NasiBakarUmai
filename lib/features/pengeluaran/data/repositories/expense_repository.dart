import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/database/app_database.dart';
import '../../../../shared/providers/app_providers.dart';

class ExpenseRepository {
  ExpenseRepository(this._db);

  final AppDatabase _db;

  Stream<List<Expense>> watchByBranch(int branchId) {
    return (_db.select(_db.expenses)
          ..where((e) => e.branchId.equals(branchId))
          ..orderBy([(e) => OrderingTerm.desc(e.expenseDate)]))
        .watch();
  }

  Stream<List<Expense>> watchByDateRange({
    required int branchId,
    required DateTime start,
    required DateTime end,
  }) {
    return (_db.select(_db.expenses)
          ..where((e) =>
              e.branchId.equals(branchId) &
              e.expenseDate.isBetweenValues(start, end))
          ..orderBy([(e) => OrderingTerm.desc(e.expenseDate)]))
        .watch();
  }

  Future<Expense?> getById(int id) {
    return (_db.select(_db.expenses)..where((e) => e.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insert({
    required int branchId,
    required int categoryId,
    required int amount,
    required DateTime expenseDate,
    required int createdByUserId,
    String? description,
  }) {
    return _db.into(_db.expenses).insert(
          ExpensesCompanion.insert(
            branchId: branchId,
            categoryId: categoryId,
            amount: amount,
            expenseDate: expenseDate,
            createdByUserId: createdByUserId,
            description: Value(description),
          ),
        );
  }

  Future<bool> update({
    required int id,
    int? categoryId,
    int? amount,
    DateTime? expenseDate,
    String? description,
  }) async {
    final rowsAffected = await (_db.update(_db.expenses)
          ..where((e) => e.id.equals(id)))
        .write(
      ExpensesCompanion(
        categoryId:
            categoryId != null ? Value(categoryId) : const Value.absent(),
        amount: amount != null ? Value(amount) : const Value.absent(),
        expenseDate:
            expenseDate != null ? Value(expenseDate) : const Value.absent(),
        description:
            description != null ? Value(description) : const Value.absent(),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return rowsAffected > 0;
  }

  Future<int> delete(int id) {
    return (_db.delete(_db.expenses)..where((e) => e.id.equals(id))).go();
  }
}

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return ExpenseRepository(db);
});
