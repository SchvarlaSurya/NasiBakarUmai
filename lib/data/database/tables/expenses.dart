import 'package:drift/drift.dart';

import 'branches.dart';
import 'expense_categories.dart';
import 'users.dart';

class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get branchId => integer().references(Branches, #id)();
  IntColumn get categoryId => integer().references(ExpenseCategories, #id)();
  IntColumn get amount => integer()(); // Rupiah
  TextColumn get description => text().nullable()();
  DateTimeColumn get expenseDate => dateTime()(); // when the expense happened
  IntColumn get createdByUserId => integer().references(Users, #id)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
