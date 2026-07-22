import 'package:drift/drift.dart';

import 'branches.dart';
import 'users.dart';

class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get invoiceNumber => text().unique()(); // e.g. "INV-20260721-001"
  IntColumn get branchId => integer().references(Branches, #id)();
  IntColumn get cashierUserId => integer().references(Users, #id)();

  IntColumn get subtotal => integer()(); // sum of items before discount
  IntColumn get discountAmount => integer().withDefault(const Constant(0))();
  TextColumn get discountType =>
      text().nullable()(); // 'percentage' or 'nominal', null if no discount
  IntColumn get total => integer()(); // subtotal - discount
  IntColumn get amountPaid => integer()();
  IntColumn get changeAmount => integer()(); // amountPaid - total

  TextColumn get paymentMethod =>
      text().withDefault(const Constant('cash'))(); // 'cash' for now
  TextColumn get notes => text().nullable()();

  BoolColumn get isVoided => boolean().withDefault(const Constant(false))();
  TextColumn get voidReason => text().nullable()();
  IntColumn get voidedByUserId => integer().nullable().references(Users, #id)();
  DateTimeColumn get voidedAt => dateTime().nullable()();

  DateTimeColumn get transactionDate => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
