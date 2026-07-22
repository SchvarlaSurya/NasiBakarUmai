import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/database/app_database.dart';
import '../../../../shared/providers/app_providers.dart';

class ExpenseCategoryRepository {
  ExpenseCategoryRepository(this._db);

  final AppDatabase _db;

  Stream<List<ExpenseCategory>> watchAll() {
    return (_db.select(_db.expenseCategories)
          ..where((c) => c.isActive.equals(true))
          ..orderBy([(c) => OrderingTerm.asc(c.name)]))
        .watch();
  }

  Future<ExpenseCategory?> getById(int id) {
    return (_db.select(_db.expenseCategories)..where((c) => c.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insert({required String name}) {
    return _db.into(_db.expenseCategories).insert(
          ExpenseCategoriesCompanion.insert(name: name),
        );
  }

  Future<int> softDelete(int id) {
    return (_db.update(_db.expenseCategories)..where((c) => c.id.equals(id)))
        .write(const ExpenseCategoriesCompanion(isActive: Value(false)));
  }
}

final expenseCategoryRepositoryProvider =
    Provider<ExpenseCategoryRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return ExpenseCategoryRepository(db);
});
