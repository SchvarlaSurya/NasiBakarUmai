import 'package:drift/drift.dart';

import 'branches.dart';
import 'users.dart';

class DailyClosings extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get branchId => integer().references(Branches, #id)();
  DateTimeColumn get closingDate => dateTime()(); // date only, time = 00:00

  IntColumn get totalSales => integer()();
  IntColumn get totalTransactions => integer()();
  IntColumn get totalVoidedTransactions => integer()();
  IntColumn get totalExpenses => integer()();
  IntColumn get netAmount => integer()(); // totalSales - totalExpenses

  TextColumn get driveFileId =>
      text().nullable()(); // Google Drive file ID after upload
  BoolColumn get isUploadedToDrive =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get uploadedAt => dateTime().nullable()();

  IntColumn get closedByUserId => integer().references(Users, #id)();
  DateTimeColumn get closedAt => dateTime().withDefault(currentDateAndTime)();
}
