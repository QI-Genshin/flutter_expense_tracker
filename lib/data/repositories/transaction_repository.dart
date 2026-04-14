import 'package:isar/isar.dart';
import 'package:uuid/uuid.dart';
import '../datasources/database_service.dart';
import '../models/transaction.dart';

class TransactionRepository {
  Future<Isar> get _db => DatabaseService.instance;

  Future<List<Transaction>> getAllTransactions() async {
    final isar = await _db;
    return isar.transactions.where().sortByDateDesc().findAll();
  }

  Future<List<Transaction>> getTransactionsByBook(String bookId) async {
    final isar = await _db;
    return isar.transactions
        .filter()
        .bookIdEqualTo(bookId)
        .sortByDateDesc()
        .findAll();
  }

  Future<List<Transaction>> getTransactionsByBookAndDateRange(
    String bookId,
    DateTime start,
    DateTime end,
  ) async {
    final isar = await _db;
    return isar.transactions
        .filter()
        .bookIdEqualTo(bookId)
        .dateBetween(start, end)
        .sortByDateDesc()
        .findAll();
  }

  Future<List<Transaction>> getTransactionsByCategory(
    String bookId,
    String categoryId,
  ) async {
    final isar = await _db;
    return isar.transactions
        .filter()
        .bookIdEqualTo(bookId)
        .categoryIdEqualTo(categoryId)
        .sortByDateDesc()
        .findAll();
  }

  Future<List<Transaction>> getTransactionsByMonth(
    String bookId,
    int year,
    int month,
  ) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);
    return getTransactionsByBookAndDateRange(bookId, start, end);
  }

  Future<List<Transaction>> getTransactionsByYear(
    String bookId,
    int year,
  ) async {
    final start = DateTime(year, 1, 1);
    final end = DateTime(year, 12, 31, 23, 59, 59);
    return getTransactionsByBookAndDateRange(bookId, start, end);
  }

  Future<Transaction?> getTransactionById(int id) async {
    final isar = await _db;
    return isar.transactions.get(id);
  }

  Future<Transaction?> getTransactionByUuid(String uuid) async {
    final isar = await _db;
    return isar.transactions.filter().uuidEqualTo(uuid).findFirst();
  }

  Future<int> saveTransaction(Transaction transaction) async {
    final isar = await _db;
    return isar.writeTxn(() => isar.transactions.put(transaction));
  }

  Future<bool> deleteTransaction(int id) async {
    final isar = await _db;
    return isar.writeTxn(() => isar.transactions.delete(id));
  }

  Future<void> deleteTransactionByUuid(String uuid) async {
    final isar = await _db;
    final transaction = await isar.transactions.filter().uuidEqualTo(uuid).findFirst();
    if (transaction != null) {
      await isar.writeTxn(() => isar.transactions.delete(transaction.id));
    }
  }

  Future<void> deleteTransactionsByBook(String bookId) async {
    final isar = await _db;
    await isar.writeTxn(() async {
      final transactions = await isar.transactions.filter().bookIdEqualTo(bookId).findAll();
      for (var t in transactions) {
        await isar.transactions.delete(t.id);
      }
    });
  }

  Future<void> deleteTransactionsByCategory(String bookId, String categoryId) async {
    final isar = await _db;
    await isar.writeTxn(() async {
      final transactions = await isar.transactions
          .filter()
          .bookIdEqualTo(bookId)
          .categoryIdEqualTo(categoryId)
          .findAll();
      for (var t in transactions) {
        await isar.transactions.delete(t.id);
      }
    });
  }

  Stream<void> watchTransactions(String bookId) async* {
    final isar = await _db;
    yield* isar.transactions.filter().bookIdEqualTo(bookId).watchLazy();
  }

  Future<Map<String, double>> getCategoryTotalsByMonth(
    String bookId,
    int year,
    int month,
  ) async {
    final transactions = await getTransactionsByMonth(bookId, year, month);
    final totals = <String, double>{};
    for (var t in transactions) {
      totals[t.categoryId] = (totals[t.categoryId] ?? 0) + t.amount;
    }
    return totals;
  }

  Future<double> getTotalByMonth(String bookId, int year, int month) async {
    final transactions = await getTransactionsByMonth(bookId, year, month);
    return transactions.fold(0.0, (sum, t) => sum + t.amount);
  }
}
