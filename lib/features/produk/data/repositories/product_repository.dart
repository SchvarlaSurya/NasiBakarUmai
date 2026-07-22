import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/database/app_database.dart';
import '../../../../shared/providers/app_providers.dart';

class ProductRepository {
  ProductRepository(this._db);

  final AppDatabase _db;

  Stream<List<Product>> watchAll() {
    return (_db.select(_db.products)
          ..where((p) => p.isActive.equals(true))
          ..orderBy([(p) => OrderingTerm.asc(p.name)]))
        .watch();
  }

  Stream<List<Product>> watchByBranch(int branchId) {
    return (_db.select(_db.products)
          ..where(
              (p) => p.isActive.equals(true) & p.branchId.equals(branchId))
          ..orderBy([(p) => OrderingTerm.asc(p.name)]))
        .watch();
  }

  Future<Product?> getById(int id) {
    return (_db.select(_db.products)..where((p) => p.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insert({
    required int branchId,
    required String name,
    required int price,
    String? category,
    String? description,
  }) {
    return _db.into(_db.products).insert(
          ProductsCompanion.insert(
            branchId: branchId,
            name: name,
            price: price,
            category: Value(category),
            description: Value(description),
          ),
        );
  }

  Future<bool> update({
    required int id,
    String? name,
    int? price,
    String? category,
    String? description,
  }) async {
    final rowsAffected = await (_db.update(_db.products)
          ..where((p) => p.id.equals(id)))
        .write(
      ProductsCompanion(
        name: name != null ? Value(name) : const Value.absent(),
        price: price != null ? Value(price) : const Value.absent(),
        category: category != null ? Value(category) : const Value.absent(),
        description:
            description != null ? Value(description) : const Value.absent(),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return rowsAffected > 0;
  }

  Future<int> softDelete(int id) {
    return (_db.update(_db.products)..where((p) => p.id.equals(id))).write(
      ProductsCompanion(
        isActive: const Value(false),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return ProductRepository(db);
});
