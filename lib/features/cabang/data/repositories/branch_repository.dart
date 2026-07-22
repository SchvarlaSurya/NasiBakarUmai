import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/database/app_database.dart';
import '../../../../shared/providers/app_providers.dart';

class BranchRepository {
  BranchRepository(this._db);

  final AppDatabase _db;

  Stream<List<Branch>> watchAll() {
    return (_db.select(_db.branches)
          ..where((b) => b.isActive.equals(true))
          ..orderBy([(b) => OrderingTerm.asc(b.name)]))
        .watch();
  }

  Stream<List<Branch>> watchAllIncludingInactive() {
    return (_db.select(_db.branches)
          ..orderBy([(b) => OrderingTerm.asc(b.name)]))
        .watch();
  }

  Future<Branch?> getById(int id) {
    return (_db.select(_db.branches)..where((b) => b.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insert({
    required String name,
    String? address,
    String? phone,
  }) {
    return _db.into(_db.branches).insert(
          BranchesCompanion.insert(
            name: name,
            address: Value(address),
            phone: Value(phone),
          ),
        );
  }

  Future<bool> update({
    required int id,
    String? name,
    String? address,
    String? phone,
  }) async {
    final rowsAffected = await (_db.update(_db.branches)
          ..where((b) => b.id.equals(id)))
        .write(
      BranchesCompanion(
        name: name != null ? Value(name) : const Value.absent(),
        address: address != null ? Value(address) : const Value.absent(),
        phone: phone != null ? Value(phone) : const Value.absent(),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return rowsAffected > 0;
  }

  Future<int> softDelete(int id) {
    return (_db.update(_db.branches)..where((b) => b.id.equals(id))).write(
      BranchesCompanion(
        isActive: const Value(false),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}

final branchRepositoryProvider = Provider<BranchRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return BranchRepository(db);
});
