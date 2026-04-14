import 'package:isar/isar.dart';
import 'package:uuid/uuid.dart';
import '../datasources/database_service.dart';
import '../models/category.dart';

class CategoryRepository {
  Future<Isar> get _db => DatabaseService.instance;

  Future<List<Category>> getAllCategories() async {
    final isar = await _db;
    return isar.categorys.where().sortBySortOrder().findAll();
  }

  Future<List<Category>> getCategoriesByBook(String bookId) async {
    final isar = await _db;
    return isar.categorys.filter().bookIdEqualTo(bookId).sortBySortOrder().findAll();
  }

  Future<List<Category>> getCategoriesByBookAndType(String bookId, TransactionType type) async {
    final isar = await _db;
    return isar.categorys
        .filter()
        .bookIdEqualTo(bookId)
        .typeEqualTo(type)
        .sortBySortOrder()
        .findAll();
  }

  Future<Category?> getCategoryById(int id) async {
    final isar = await _db;
    return isar.categorys.get(id);
  }

  Future<Category?> getCategoryByUuid(String uuid) async {
    final isar = await _db;
    return isar.categorys.filter().uuidEqualTo(uuid).findFirst();
  }

  Future<int> saveCategory(Category category) async {
    final isar = await _db;
    return isar.writeTxn(() => isar.categorys.put(category));
  }

  Future<bool> deleteCategory(int id) async {
    final isar = await _db;
    return isar.writeTxn(() => isar.categorys.delete(id));
  }

  Future<void> deleteCategoryByUuid(String bookId, String uuid) async {
    await DatabaseService.deleteCategoryCascade(bookId, uuid);
  }

  Future<void> deleteCategoriesByBook(String bookId) async {
    final isar = await _db;
    await isar.writeTxn(() async {
      final categories = await isar.categorys.filter().bookIdEqualTo(bookId).findAll();
      for (var c in categories) {
        await isar.categorys.delete(c.id);
      }
    });
  }

  Stream<void> watchCategories(String bookId) async* {
    final isar = await _db;
    yield* isar.categorys.filter().bookIdEqualTo(bookId).watchLazy();
  }

  Future<void> initializeDefaultCategories(String bookId) async {
    final isar = await _db;
    final existing = await isar.categorys.filter().bookIdEqualTo(bookId).findAll();
    if (existing.isNotEmpty) return;

    final now = DateTime.now();
    final defaultCategories = <Category>[
      Category.create(
        uuid: 'cat_income_salary',
        bookId: bookId,
        name: 'Salary',
        iconCode: '0xe3af',
        color: 0xFF4CAF50,
        type: TransactionType.income,
        sortOrder: 0,
        createdAt: now,
      ),
      Category.create(
        uuid: 'cat_income_investment',
        bookId: bookId,
        name: 'Investment',
        iconCode: '0xe226',
        color: 0xFF2196F3,
        type: TransactionType.income,
        sortOrder: 1,
        createdAt: now,
      ),
      Category.create(
        uuid: 'cat_income_other',
        bookId: bookId,
        name: 'Other Income',
        iconCode: '0xe3d1',
        color: 0xFF9C27B0,
        type: TransactionType.income,
        sortOrder: 2,
        createdAt: now,
      ),
      Category.create(
        uuid: 'cat_expense_food',
        bookId: bookId,
        name: 'Food & Dining',
        iconCode: '0xe56c',
        color: 0xFFFF9800,
        type: TransactionType.expense,
        sortOrder: 0,
        createdAt: now,
      ),
      Category.create(
        uuid: 'cat_expense_transport',
        bookId: bookId,
        name: 'Transportation',
        iconCode: '0xe1d7',
        color: 0xFF607D8B,
        type: TransactionType.expense,
        sortOrder: 1,
        createdAt: now,
      ),
      Category.create(
        uuid: 'cat_expense_shopping',
        bookId: bookId,
        name: 'Shopping',
        iconCode: '0xe59c',
        color: 0xFFE91E63,
        type: TransactionType.expense,
        sortOrder: 2,
        createdAt: now,
      ),
      Category.create(
        uuid: 'cat_expense_entertainment',
        bookId: bookId,
        name: 'Entertainment',
        iconCode: '0xe40f',
        color: 0xFF673AB7,
        type: TransactionType.expense,
        sortOrder: 3,
        createdAt: now,
      ),
      Category.create(
        uuid: 'cat_expense_bills',
        bookId: bookId,
        name: 'Bills & Utilities',
        iconCode: '0xe8b9',
        color: 0xFFF44336,
        type: TransactionType.expense,
        sortOrder: 4,
        createdAt: now,
      ),
      Category.create(
        uuid: 'cat_expense_health',
        bookId: bookId,
        name: 'Health',
        iconCode: '0xe3f3',
        color: 0xFF00BCD4,
        type: TransactionType.expense,
        sortOrder: 5,
        createdAt: now,
      ),
      Category.create(
        uuid: 'cat_expense_education',
        bookId: bookId,
        name: 'Education',
        iconCode: '0xe80c',
        color: 0xFF3F51B5,
        type: TransactionType.expense,
        sortOrder: 6,
        createdAt: now,
      ),
      Category.create(
        uuid: 'cat_expense_other',
        bookId: bookId,
        name: 'Other',
        iconCode: '0xe8fe',
        color: 0xFF795548,
        type: TransactionType.expense,
        sortOrder: 7,
        createdAt: now,
      ),
    ];

    await isar.writeTxn(() async {
      for (var category in defaultCategories) {
        await isar.categorys.put(category);
      }
    });
  }
}
