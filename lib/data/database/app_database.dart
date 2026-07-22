import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/branches.dart';
import 'tables/daily_closings.dart';
import 'tables/expense_categories.dart';
import 'tables/expenses.dart';
import 'tables/products.dart';
import 'tables/transaction_items.dart';
import 'tables/transactions.dart';
import 'tables/users.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Branches,
  Users,
  Products,
  ExpenseCategories,
  Expenses,
  Transactions,
  TransactionItems,
  DailyClosings,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _seedInitialData();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          // Future migrations go here
        },
      );

  Future<void> _seedInitialData() async {
    // Seed default branch
    await into(branches).insert(
      BranchesCompanion.insert(
        name: 'Cabang Utama',
        address: const Value('Alamat cabang utama'),
      ),
    );

    // Seed default owner user
    // Password 'admin123' hashed with SHA-256:
    // sha256('admin123') = 240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9
    await into(users).insert(
      UsersCompanion.insert(
        username: 'owner',
        passwordHash:
            '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9',
        fullName: 'Owner',
        role: 'owner',
        branchId: const Value(null), // owner has null branch = access all
      ),
    );

    // Seed default expense categories
    for (final name in ['Pembelian Barang', 'Jasa', 'Operasional', 'Lainnya']) {
      await into(expenseCategories).insert(
        ExpenseCategoriesCompanion.insert(name: name),
      );
    }
  }

  Stream<List<Product>> watchAllProducts() {
    return (select(products)..where((p) => p.isActive.equals(true))).watch();
  }

  Future<int> insertProduct(ProductsCompanion product) {
    return into(products).insert(product);
  }

  Future<int> deleteProduct(int id) {
    return (delete(products)..where((p) => p.id.equals(id))).go();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'umai_pos.db'));
    return NativeDatabase.createInBackground(file);
  });
}
