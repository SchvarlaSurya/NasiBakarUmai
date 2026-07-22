import 'package:drift/drift.dart';

import 'products.dart';
import 'transactions.dart';

class TransactionItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get transactionId => integer().references(Transactions, #id)();
  IntColumn get productId => integer().references(Products, #id)();

  // Snapshot at time of transaction — immutable
  TextColumn get productName => text()();
  IntColumn get unitPrice => integer()();
  IntColumn get quantity => integer()();
  IntColumn get subtotal => integer()(); // unitPrice * quantity

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
