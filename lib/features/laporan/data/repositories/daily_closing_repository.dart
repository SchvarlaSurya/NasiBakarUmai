import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/database/app_database.dart';
import '../../../../shared/providers/app_providers.dart';

class DailyClosingRepository {
  DailyClosingRepository(this._db);

  final AppDatabase _db;

  Stream<List<DailyClosing>> watchByBranch(int branchId) {
    return (_db.select(_db.dailyClosings)
          ..where((c) => c.branchId.equals(branchId))
          ..orderBy([(c) => OrderingTerm.desc(c.closingDate)]))
        .watch();
  }

  Future<DailyClosing?> getByBranchAndDate({
    required int branchId,
    required DateTime date,
  }) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return (_db.select(_db.dailyClosings)
          ..where((c) =>
              c.branchId.equals(branchId) &
              c.closingDate.isBetweenValues(start, end)))
        .getSingleOrNull();
  }

  Future<int> insert(DailyClosingsCompanion companion) {
    return _db.into(_db.dailyClosings).insert(companion);
  }

  Future<int> markUploadedToDrive({
    required int id,
    required String driveFileId,
  }) {
    return (_db.update(_db.dailyClosings)..where((c) => c.id.equals(id)))
        .write(
      DailyClosingsCompanion(
        isUploadedToDrive: const Value(true),
        driveFileId: Value(driveFileId),
        uploadedAt: Value(DateTime.now()),
      ),
    );
  }
}

final dailyClosingRepositoryProvider =
    Provider<DailyClosingRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DailyClosingRepository(db);
});
