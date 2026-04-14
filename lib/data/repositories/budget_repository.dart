import 'package:isar/isar.dart';
import 'package:uuid/uuid.dart';
import '../datasources/database_service.dart';
import '../models/budget.dart';

class BudgetRepository {
  Future<Isar> get _db => DatabaseService.instance;

  Future<List<Budget>> getAllBudgets() async {
    final isar = await _db;
    return isar.budgets.where().findAll();
  }

  Future<List<Budget>> getBudgetsByBook(String bookId) async {
    final isar = await _db;
    return isar.budgets.filter().bookIdEqualTo(bookId).findAll();
  }

  Future<List<Budget>> getBudgetsByMonth(String bookId, int year, int month) async {
    final isar = await _db;
    return isar.budgets
        .filter()
        .bookIdEqualTo(bookId)
        .yearEqualTo(year)
        .monthEqualTo(month)
        .findAll();
  }

  Future<List<Budget>> getBudgetsByYear(String bookId, int year) async {
    final isar = await _db;
    return isar.budgets
        .filter()
        .bookIdEqualTo(bookId)
        .yearEqualTo(year)
        .findAll();
  }

  Future<Budget?> getBudgetByCategoryAndMonth(
    String bookId,
    String categoryId,
    int year,
    int month,
  ) async {
    final isar = await _db;
    final budgets = await isar.budgets
        .filter()
        .bookIdEqualTo(bookId)
        .categoryIdEqualTo(categoryId)
        .yearEqualTo(year)
        .monthEqualTo(month)
        .findAll();
    return budgets.isNotEmpty ? budgets.first : null;
  }

  Future<Budget?> getBudgetById(int id) async {
    final isar = await _db;
    return isar.budgets.get(id);
  }

  Future<Budget?> getBudgetByUuid(String uuid) async {
    final isar = await _db;
    return isar.budgets.filter().uuidEqualTo(uuid).findFirst();
  }

  Future<int> saveBudget(Budget budget) async {
    final isar = await _db;
    return isar.writeTxn(() => isar.budgets.put(budget));
  }

  Future<bool> deleteBudget(int id) async {
    final isar = await _db;
    return isar.writeTxn(() => isar.budgets.delete(id));
  }

  Future<void> deleteBudgetByUuid(String uuid) async {
    final isar = await _db;
    final budget = await isar.budgets.filter().uuidEqualTo(uuid).findFirst();
    if (budget != null) {
      await isar.writeTxn(() => isar.budgets.delete(budget.id));
    }
  }

  Future<void> deleteBudgetsByBook(String bookId) async {
    final isar = await _db;
    await isar.writeTxn(() async {
      final budgets = await isar.budgets.filter().bookIdEqualTo(bookId).findAll();
      for (var b in budgets) {
        await isar.budgets.delete(b.id);
      }
    });
  }

  Future<void> deleteBudgetsByCategory(String bookId, String categoryId) async {
    final isar = await _db;
    await isar.writeTxn(() async {
      final budgets = await isar.budgets
          .filter()
          .bookIdEqualTo(bookId)
          .categoryIdEqualTo(categoryId)
          .findAll();
      for (var b in budgets) {
        await isar.budgets.delete(b.id);
      }
    });
  }

  Stream<void> watchBudgets(String bookId) async* {
    final isar = await _db;
    yield* isar.budgets.filter().bookIdEqualTo(bookId).watchLazy();
  }

  Future<void> copyBudgetsToNextMonth(String bookId, int fromYear, int fromMonth, int toYear, int toMonth) async {
    final isar = await _db;
    final budgets = await getBudgetsByMonth(bookId, fromYear, fromMonth);
    final now = DateTime.now();
    
    await isar.writeTxn(() async {
      for (var oldBudget in budgets) {
        final newBudget = Budget.create(
          uuid: const Uuid().v4(),
          bookId: bookId,
          categoryId: oldBudget.categoryId,
          amount: oldBudget.amount,
          month: toMonth,
          year: toYear,
          createdAt: now,
        );
        await isar.budgets.put(newBudget);
      }
    });
  }
}
