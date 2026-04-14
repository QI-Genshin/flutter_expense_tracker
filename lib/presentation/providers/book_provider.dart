import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/book.dart';
import '../../data/repositories/book_repository.dart';
import '../../data/repositories/category_repository.dart';

final bookRepositoryProvider = Provider<BookRepository>((ref) {
  return BookRepository();
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository();
});

final currentBookIdProvider = StateProvider<String?>((ref) => null);

final currentBookProvider = Provider<Book?>((ref) {
  final bookId = ref.watch(currentBookIdProvider);
  if (bookId == null) return null;
  final books = ref.watch(booksProvider).valueOrNull ?? [];
  return books.cast<Book?>().firstWhere(
    (b) => b?.uuid == bookId,
    orElse: () => null,
  );
});

class BooksNotifier extends AsyncNotifier<List<Book>> {
  @override
  Future<List<Book>> build() async {
    return _fetchBooks();
  }

  Future<List<Book>> _fetchBooks() async {
    final repository = ref.read(bookRepositoryProvider);
    return repository.getAllBooks();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchBooks());
  }

  Future<Book?> addBook({
    required String name,
    String? description,
    required String currency,
    bool isDefault = false,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(bookRepositoryProvider);
      final book = Book.create(
        uuid: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        description: description,
        currency: currency,
        createdAt: DateTime.now(),
        isDefault: isDefault,
      );
      await repository.saveBook(book);
      return repository.getAllBooks();
    });
    return state.valueOrNull?.last;
  }

  Future<void> updateBook(Book book) async {
    book.updatedAt = DateTime.now();
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(bookRepositoryProvider);
      await repository.saveBook(book);
      return repository.getAllBooks();
    });
  }

  Future<void> deleteBook(String uuid) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(bookRepositoryProvider);
      await repository.deleteBookByUuid(uuid);
      if (ref.read(currentBookIdProvider) == uuid) {
        ref.read(currentBookIdProvider.notifier).state = null;
      }
      return repository.getAllBooks();
    });
  }

  Future<void> setDefaultBook(String uuid) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(bookRepositoryProvider);
      await repository.setDefaultBook(uuid);
      return repository.getAllBooks();
    });
  }

  Future<Book> initializeDefaultBook() async {
    final repository = ref.read(bookRepositoryProvider);
    var books = await repository.getAllBooks();
    
    if (books.isEmpty) {
      final book = await repository.createDefaultBook();
      final categoryRepo = ref.read(categoryRepositoryProvider);
      await categoryRepo.initializeDefaultCategories(book.uuid);
      books = await repository.getAllBooks();
    }

    final defaultBook = books.firstWhere(
      (b) => b.isDefault,
      orElse: () => books.first,
    );

    ref.read(currentBookIdProvider.notifier).state = defaultBook.uuid;
    state = AsyncValue.data(books);
    return defaultBook;
  }
}

final booksProvider = AsyncNotifierProvider<BooksNotifier, List<Book>>(() {
  return BooksNotifier();
});

final bookStatsProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, bookId) async {
  final categoryRepo = ref.read(categoryRepositoryProvider);
  final categories = await categoryRepo.getCategoriesByBook(bookId);
  
  return {
    'totalCategories': categories.length,
    'incomeCategories': categories.where((c) => c.type.name == 'income').length,
    'expenseCategories': categories.where((c) => c.type.name == 'expense').length,
  };
});
