import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/database/app_database.dart';
import '../../../../shared/providers/app_providers.dart';

class UserRepository {
  UserRepository(this._db);

  final AppDatabase _db;

  Stream<List<User>> watchAll() {
    return (_db.select(_db.users)
          ..where((u) => u.isActive.equals(true))
          ..orderBy([(u) => OrderingTerm.asc(u.fullName)]))
        .watch();
  }

  Future<User?> getById(int id) {
    return (_db.select(_db.users)..where((u) => u.id.equals(id)))
        .getSingleOrNull();
  }

  Future<User?> getByUsername(String username) {
    return (_db.select(_db.users)..where((u) => u.username.equals(username)))
        .getSingleOrNull();
  }

  Future<int> insert({
    required String username,
    required String passwordHash,
    required String fullName,
    required String role,
    int? branchId,
  }) {
    return _db.into(_db.users).insert(
          UsersCompanion.insert(
            username: username,
            passwordHash: passwordHash,
            fullName: fullName,
            role: role,
            branchId: Value(branchId),
          ),
        );
  }

  Future<bool> update({
    required int id,
    String? fullName,
    String? role,
    int? branchId,
    String? passwordHash,
  }) async {
    final rowsAffected = await (_db.update(_db.users)
          ..where((u) => u.id.equals(id)))
        .write(
      UsersCompanion(
        fullName: fullName != null ? Value(fullName) : const Value.absent(),
        role: role != null ? Value(role) : const Value.absent(),
        branchId: branchId != null ? Value(branchId) : const Value.absent(),
        passwordHash:
            passwordHash != null ? Value(passwordHash) : const Value.absent(),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return rowsAffected > 0;
  }

  Future<int> softDelete(int id) {
    return (_db.update(_db.users)..where((u) => u.id.equals(id))).write(
      UsersCompanion(
        isActive: const Value(false),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return UserRepository(db);
});
