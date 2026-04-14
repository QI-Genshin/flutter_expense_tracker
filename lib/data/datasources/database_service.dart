import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/book.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../models/budget.dart';

abstract class DatabaseServiceBase {
  Future<Isar> get instance;
  Future<void> close();
  Future<void> clearAllData();
  Future<void> deleteBookCascade(String bookId);
  Future<void> deleteCategoryCascade(String bookId, String categoryId);
}

class DatabaseService implements DatabaseServiceBase {
  static Isar? _isar;
  static bool _isInitialized = false;

  @override
  Future<Isar> get instance async {
    if (_isar != null && _isInitialized) return _isar!;
    _isar = await _initDb();
    _isInitialized = true;
    return _isar!;
  }

  Future<Isar> _initDb() async {
    String? dir;

    if (!kIsWeb) {
      final appDir = await getApplicationDocumentsDirectory();
      dir = appDir.path;
    }

    final isar = await Isar.open(
      [BookSchema, CategorySchema, TransactionSchema, BudgetSchema],
      directory: dir ?? '',
      inspector: !kReleaseMode,
    );

    return isar;
  }

  @override
  Future<void> close() async {
    await _isar?.close();
    _isar = null;
    _isInitialized = false;
  }

  @override
  Future<void> clearAllData() async {
    final isar = await instance;
    await isar.writeTxn(() async {
      await isar.clear();
    });
  }

  @override
  Future<void> deleteBookCascade(String bookId) async {
    final isar = await instance;
    await isar.writeTxn(() async {
      final transactions = await isar.transactions.filter().bookIdEqualTo(bookId).findAll();
      for (var t in transactions) {
        await isar.transactions.delete(t.id);
      }

      final categories = await isar.categorys.filter().bookIdEqualTo(bookId).findAll();
      for (var c in categories) {
        await isar.categorys.delete(c.id);
      }

      final budgets = await isar.budgets.filter().bookIdEqualTo(bookId).findAll();
      for (var b in budgets) {
        await isar.budgets.delete(b.id);
      }

      final book = await isar.books.filter().uuidEqualTo(bookId).findFirst();
      if (book != null) {
        await isar.books.delete(book.id);
      }
    });
  }

  @override
  Future<void> deleteCategoryCascade(String bookId, String categoryId) async {
    final isar = await instance;
    await isar.writeTxn(() async {
      final transactions = await isar.transactions
          .filter()
          .bookIdEqualTo(bookId)
          .categoryIdEqualTo(categoryId)
          .findAll();
      for (var t in transactions) {
        await isar.transactions.delete(t.id);
      }

      final budgets = await isar.budgets
          .filter()
          .bookIdEqualTo(bookId)
          .categoryIdEqualTo(categoryId)
          .findAll();
      for (var b in budgets) {
        await isar.budgets.delete(b.id);
      }

      final category = await isar.categorys.filter().uuidEqualTo(categoryId).findFirst();
      if (category != null) {
        await isar.categorys.delete(category.id);
      }
    });
  }
}

DatabaseServiceBase createDatabaseService() => DatabaseService();
