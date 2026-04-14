import 'database_service.dart';
import '../../models/book.dart';

class BookRepository {
  Future<Isar> get _db => DatabaseService().instance;

  Future<List<Book>> getAllBooks() async {
    final isar = await _db;
    return isar.books.where().sortByCreatedAt().findAll();
  }

  Future<Book?> getBookById(int id) async {
    final isar = await _db;
    return isar.books.get(id);
  }

  Future<Book?> getBookByUuid(String uuid) async {
    final isar = await _db;
    return isar.books.filter().uuidEqualTo(uuid).findFirst();
  }

  Future<Book?> getDefaultBook() async {
    final isar = await _db;
    return isar.books.filter().isDefaultEqualTo(true).findFirst();
  }

  Future<Book?> getBookByName(String name) async {
    final isar = await _db;
    return isar.books.filter().nameEqualTo(name).findFirst();
  }

  Future<int> saveBook(Book book) async {
    final isar = await _db;
    return isar.writeTxn(() => isar.books.put(book));
  }

  Future<bool> deleteBook(int id) async {
    final isar = await _db;
    return isar.writeTxn(() => isar.books.delete(id));
  }

  Future<void> deleteBookByUuid(String uuid) async {
    await DatabaseService().deleteBookCascade(uuid);
  }

  Future<void> setDefaultBook(String uuid) async {
    final isar = await _db;
    await isar.writeTxn(() async {
      final allBooks = await isar.books.where().findAll();
      for (var book in allBooks) {
        book.isDefault = book.uuid == uuid;
        await isar.books.put(book);
      }
    });
  }

  Future<Book> createDefaultBook() async {
    final now = DateTime.now();
    final book = Book.create(
      uuid: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'My Wallet',
      description: 'Default expense book',
      currency: 'USD',
      createdAt: now,
      isDefault: true,
    );
    await saveBook(book);
    return book;
  }

  Stream<void> watchBooks() async* {
    final isar = await _db;
    yield* isar.books.watchLazy();
  }
}
