import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/category.dart';
import '../../data/repositories/category_repository.dart';
import 'book_provider.dart';

class CategoriesNotifier extends FamilyAsyncNotifier<List<Category>, String> {
  @override
  Future<List<Category>> build(String arg) async {
    return _fetchCategories(arg);
  }

  Future<List<Category>> _fetchCategories(String bookId) async {
    final repository = ref.read(categoryRepositoryProvider);
    return repository.getCategoriesByBook(bookId);
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchCategories(arg));
  }

  Future<Category?> addCategory({
    required String name,
    required String iconCode,
    required int color,
    required TransactionType type,
    int? sortOrder,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(categoryRepositoryProvider);
      final category = Category.create(
        uuid: DateTime.now().millisecondsSinceEpoch.toString(),
        bookId: arg,
        name: name,
        iconCode: iconCode,
        color: color,
        type: type,
        sortOrder: sortOrder ?? 0,
        createdAt: DateTime.now(),
      );
      await repository.saveCategory(category);
      return repository.getCategoriesByBook(arg);
    });
    return state.valueOrNull?.last;
  }

  Future<void> updateCategory(Category category) async {
    category.updatedAt = DateTime.now();
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(categoryRepositoryProvider);
      await repository.saveCategory(category);
      return repository.getCategoriesByBook(arg);
    });
  }

  Future<void> deleteCategory(String uuid) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(categoryRepositoryProvider);
      await repository.deleteCategoryByUuid(arg, uuid);
      return repository.getCategoriesByBook(arg);
    });
  }

  Future<void> reorderCategories(List<Category> categories) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(categoryRepositoryProvider);
      for (var i = 0; i < categories.length; i++) {
        categories[i].sortOrder = i;
        await repository.saveCategory(categories[i]);
      }
      return repository.getCategoriesByBook(arg);
    });
  }
}

final categoriesProvider = AsyncNotifierProvider.family<CategoriesNotifier, List<Category>, String>(() {
  return CategoriesNotifier();
});

final incomeCategoriesProvider = Provider.family<List<Category>, String>((ref, bookId) {
  final categories = ref.watch(categoriesProvider(bookId)).valueOrNull ?? [];
  return categories.where((c) => c.type == TransactionType.income).toList()
    ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
});

final expenseCategoriesProvider = Provider.family<List<Category>, String>((ref, bookId) {
  final categories = ref.watch(categoriesProvider(bookId)).valueOrNull ?? [];
  return categories.where((c) => c.type == TransactionType.expense).toList()
    ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
});

final categoryByIdProvider = Provider.family<Category?, ({String bookId, String categoryId})>((ref, params) {
  final categories = ref.watch(categoriesProvider(params.bookId)).valueOrNull ?? [];
  return categories.cast<Category?>().firstWhere(
    (c) => c?.uuid == params.categoryId,
    orElse: () => null,
  );
});

final currentBookCategoriesProvider = Provider<List<Category>>((ref) {
  final bookId = ref.watch(currentBookIdProvider) ?? '';
  if (bookId.isEmpty) return [];
  return ref.watch(categoriesProvider(bookId)).valueOrNull ?? [];
});

final currentBookIncomeCategoriesProvider = Provider<List<Category>>((ref) {
  final bookId = ref.watch(currentBookIdProvider) ?? '';
  if (bookId.isEmpty) return [];
  return ref.watch(incomeCategoriesProvider(bookId));
});

final currentBookExpenseCategoriesProvider = Provider<List<Category>>((ref) {
  final bookId = ref.watch(currentBookIdProvider) ?? '';
  if (bookId.isEmpty) return [];
  return ref.watch(expenseCategoriesProvider(bookId));
});
