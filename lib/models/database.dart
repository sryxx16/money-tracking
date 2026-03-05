// p/lib/models/database.dart

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:project_akhir1/models/category.dart';
import 'package:project_akhir1/models/transaction.dart';
import 'package:project_akhir1/models/transaction_with_category.dart';

part 'database.g.dart';

class CategoryWithTotal {
  final String categoryName;
  final int totalAmount;

  CategoryWithTotal({required this.categoryName, required this.totalAmount});
}

@DriftDatabase(tables: [Categories, Transactions])
class AppDb extends _$AppDb {
  // --- MULAI PERUBAHAN ---

  // Jadikan AppDb sebuah Singleton.
  // Ini memastikan hanya ada satu instance database di seluruh aplikasi.
  static final AppDb _instance = AppDb._internal();

  factory AppDb() {
    return _instance;
  }

  AppDb._internal() : super(_openConnection());

  // --- AKHIR PERUBAHAN ---

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
  );

  // == CRUD KATEGORI & TRANSAKSI ==
  Future<List<Category>> getAllCategoryRepo(int type) async {
    return await (select(categories)
      ..where((tbl) => tbl.type.equals(type))).get();
  }

  Future<void> updateCategoryRepo(int id, String newName) async {
    await (update(categories)..where(
      (t) => t.id.equals(id),
    )).write(CategoriesCompanion(name: Value(newName)));
  }

  Future<void> deleteCategoryRepo(int id) async {
    await (delete(categories)..where((t) => t.id.equals(id))).go();
  }

  Future<void> updateTransactionRepo(
    int id,
    int amount,
    int categoryId,
    DateTime transactionDate,
    String nameDetail,
  ) async {
    await (update(transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        description: Value(nameDetail),
        amount: Value(amount),
        category_id: Value(categoryId),
        transaction_date: Value(transactionDate),
        updated_at: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteTransactionRepo(int id) async {
    await (delete(transactions)..where((t) => t.id.equals(id))).go();
  }

  // == QUERY UNTUK HALAMAN HOME ==
  Stream<List<TransactionWithCategory>> getTransactionByDateRepo(
    DateTime date,
  ) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59, 999);

    final query =
        select(transactions).join([
            innerJoin(
              categories,
              categories.id.equalsExp(transactions.category_id),
            ),
          ])
          ..where(
            transactions.transaction_date.isBetweenValues(startOfDay, endOfDay),
          )
          ..orderBy([OrderingTerm.desc(transactions.created_at)]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return TransactionWithCategory(
          row.readTable(transactions),
          row.readTable(categories),
        );
      }).toList();
    });
  }

  // INI FUNGSI YANG HILANG DARI FILE ANDA
  Stream<int> getTotalByDate(int type, DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
    final amountExp = transactions.amount.sum();

    final query =
        select(transactions).join([
            innerJoin(
              categories,
              categories.id.equalsExp(transactions.category_id),
            ),
          ])
          ..addColumns([amountExp])
          ..where(categories.type.equals(type))
          ..where(
            transactions.transaction_date.isBetweenValues(startOfDay, endOfDay),
          );

    return query.watchSingle().map((row) => row.read(amountExp) ?? 0);
  }

  // == QUERY UNTUK HALAMAN LAPORAN ==
  Future<int> calculateTotalForDateRange(
    int type,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final amountExp = transactions.amount.sum();
    final query =
        select(transactions).join([
            innerJoin(
              categories,
              categories.id.equalsExp(transactions.category_id),
            ),
          ])
          ..addColumns([amountExp])
          ..where(categories.type.equals(type))
          ..where(
            transactions.transaction_date.isBetweenValues(startDate, endDate),
          );

    final result = await query.getSingleOrNull();
    return result?.read(amountExp) ?? 0;
  }

  Future<List<CategoryWithTotal>> getExpenseByCategory(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final amountSum = transactions.amount.sum();
    final query =
        select(transactions).join([
            innerJoin(
              categories,
              categories.id.equalsExp(transactions.category_id),
            ),
          ])
          ..addColumns([amountSum])
          ..where(categories.type.equals(2))
          ..where(
            transactions.transaction_date.isBetweenValues(startDate, endDate),
          )
          ..groupBy([categories.id]);

    final results = await query.get();

    return results.map((row) {
      final category = row.readTable(categories);
      final total = row.read(amountSum) ?? 0;
      return CategoryWithTotal(categoryName: category.name, totalAmount: total);
    }).toList();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'db.sqlite'));
    return NativeDatabase(file);
  });
}
