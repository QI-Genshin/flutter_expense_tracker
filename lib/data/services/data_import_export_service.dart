import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/book.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../models/budget.dart';
import '../datasources/database_service.dart';

class ExportData {
  final List<Book> books;
  final List<Category> categories;
  final List<Transaction> transactions;
  final List<Budget> budgets;
  final DateTime exportedAt;
  final String version;

  ExportData({
    required this.books,
    required this.categories,
    required this.transactions,
    required this.budgets,
    required this.exportedAt,
    this.version = '1.0',
  });

  Map<String, dynamic> toJson() {
    return {
      'version': version,
      'exportedAt': exportedAt.toIso8601String(),
      'books': books.map((b) => b.toJson()).toList(),
      'categories': categories.map((c) => c.toJson()).toList(),
      'transactions': transactions.map((t) => t.toJson()).toList(),
      'budgets': budgets.map((b) => b.toJson()).toList(),
    };
  }

  static ExportData fromJson(Map<String, dynamic> json) {
    return ExportData(
      version: json['version'] as String? ?? '1.0',
      exportedAt: DateTime.parse(json['exportedAt'] as String),
      books: (json['books'] as List<dynamic>?)
          ?.map((b) => Book.fromJson(b as Map<String, dynamic>))
          .toList() ?? [],
      categories: (json['categories'] as List<dynamic>?)
          ?.map((c) => Category.fromJson(c as Map<String, dynamic>))
          .toList() ?? [],
      transactions: (json['transactions'] as List<dynamic>?)
          ?.map((t) => Transaction.fromJson(t as Map<String, dynamic>))
          .toList() ?? [],
      budgets: (json['budgets'] as List<dynamic>?)
          ?.map((b) => Budget.fromJson(b as Map<String, dynamic>))
          .toList() ?? [],
    );
  }
}

class DataImportExportService {
  Future<String> exportToJson() async {
    final isar = await DatabaseService.instance;
    final books = await isar.books.where().findAll();
    final categories = await isar.categorys.where().findAll();
    final transactions = await isar.transactions.where().findAll();
    final budgets = await isar.budgets.where().findAll();

    final exportData = ExportData(
      books: books,
      categories: categories,
      transactions: transactions,
      budgets: budgets,
      exportedAt: DateTime.now(),
    );

    return const JsonEncoder.withIndent('  ').convert(exportData.toJson());
  }

  Future<String> exportBookToJson(String bookId) async {
    final isar = await DatabaseService.instance;
    final books = await isar.books.filter().uuidEqualTo(bookId).findAll();
    final categories = await isar.categorys.filter().bookIdEqualTo(bookId).findAll();
    final transactions = await isar.transactions.filter().bookIdEqualTo(bookId).findAll();
    final budgets = await isar.budgets.filter().bookIdEqualTo(bookId).findAll();

    final exportData = ExportData(
      books: books,
      categories: categories,
      transactions: transactions,
      budgets: budgets,
      exportedAt: DateTime.now(),
    );

    return const JsonEncoder.withIndent('  ').convert(exportData.toJson());
  }

  Future<String> exportTransactionsToCsv({String? bookId}) async {
    final isar = await DatabaseService.instance;
    List<Transaction> transactions;
    if (bookId != null) {
      transactions = await isar.transactions
          .filter()
          .bookIdEqualTo(bookId)
          .sortByDateDesc()
          .findAll();
    } else {
      transactions = await isar.transactions.where().sortByDateDesc().findAll();
    }
    final categories = await isar.categorys.where().findAll();

    final buffer = StringBuffer();
    buffer.writeln(Transaction.csvHeader());

    for (var t in transactions) {
      final category = categories.firstWhere(
        (c) => c.uuid == t.categoryId,
        orElse: () => Category()..name = 'Unknown',
      );
      buffer.writeln('"${t.uuid}","${t.bookId}","${t.categoryId}",${t.amount},"${t.date.toIso8601String()}","${t.note ?? ''}","${t.tags.join(';')}","${t.createdAt.toIso8601String()}","${t.updatedAt?.toIso8601String() ?? ''}"');
    }

    return buffer.toString();
  }

  Future<String> exportCategoriesToCsv({String? bookId}) async {
    final isar = await DatabaseService.instance;
    List<Category> categories;
    if (bookId != null) {
      categories = await isar.categorys.filter().bookIdEqualTo(bookId).findAll();
    } else {
      categories = await isar.categorys.where().findAll();
    }

    final buffer = StringBuffer();
    buffer.writeln(Category.csvHeader());

    for (var c in categories) {
      buffer.writeln(c.toCsvRow());
    }

    return buffer.toString();
  }

  Future<String> exportBooksToCsv() async {
    final isar = await DatabaseService.instance;
    final books = await isar.books.where().findAll();

    final buffer = StringBuffer();
    buffer.writeln(Book.csvHeader());

    for (var b in books) {
      buffer.writeln(b.toCsvRow());
    }

    return buffer.toString();
  }

  Future<void> importFromJson(String jsonString) async {
    final data = ExportData.fromJson(jsonDecode(jsonString));
    final isar = await DatabaseService.instance;

    await isar.writeTxn(() async {
      for (var book in data.books) {
        final existing = await isar.books.filter().uuidEqualTo(book.uuid).findFirst();
        if (existing == null) {
          await isar.books.put(book);
        }
      }

      for (var category in data.categories) {
        final existing = await isar.categorys.filter().uuidEqualTo(category.uuid).findFirst();
        if (existing == null) {
          await isar.categorys.put(category);
        }
      }

      for (var transaction in data.transactions) {
        final existing = await isar.transactions.filter().uuidEqualTo(transaction.uuid).findFirst();
        if (existing == null) {
          await isar.transactions.put(transaction);
        }
      }

      for (var budget in data.budgets) {
        final existing = await isar.budgets.filter().uuidEqualTo(budget.uuid).findFirst();
        if (existing == null) {
          await isar.budgets.put(budget);
        }
      }
    });
  }

  Future<int> importTransactionsFromCsv(String csvContent, String bookId) async {
    final lines = const LineSplitter().convert(csvContent);
    if (lines.length <= 1) return 0;

    lines.removeAt(0);
    final isar = await DatabaseService.instance;
    int importCount = 0;

    await isar.writeTxn(() async {
      for (var line in lines) {
        if (line.trim().isEmpty) continue;
        
        try {
          final values = _parseCsvLine(line);
          if (values.length < 7) continue;

          final transaction = Transaction.create(
            uuid: values[0],
            bookId: bookId,
            categoryId: values[2],
            amount: double.tryParse(values[3]) ?? 0,
            date: DateTime.tryParse(values[4]) ?? DateTime.now(),
            note: values[5],
            tags: values[6].isNotEmpty ? values[6].split(';') : [],
            createdAt: DateTime.tryParse(values[7]) ?? DateTime.now(),
            updatedAt: values.length > 8 && values[8].isNotEmpty 
                ? DateTime.tryParse(values[8]) 
                : null,
          );

          final existing = await isar.transactions.filter().uuidEqualTo(transaction.uuid).findFirst();
          if (existing == null) {
            await isar.transactions.put(transaction);
            importCount++;
          }
        } catch (e) {
          continue;
        }
      }
    });

    return importCount;
  }

  List<String> _parseCsvLine(String line) {
    final result = <String>[];
    var current = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < line.length; i++) {
      final char = line[i];
      if (char == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          current.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (char == ',' && !inQuotes) {
        result.add(current.toString());
        current = StringBuffer();
      } else {
        current.write(char);
      }
    }
    result.add(current.toString());

    return result;
  }

  Future<File?> saveExportToFile(String content, String filename) async {
    if (kIsWeb) return null;
    
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$filename');
    return file.writeAsString(content);
  }

  Future<void> shareExport(String content, String filename) async {
    if (kIsWeb) return;

    final file = await saveExportToFile(content, filename);
    if (file != null) {
      await Share.shareXFiles([XFile(file.path)], text: 'Expense Tracker Export');
    }
  }

  Future<String?> readImportFile(String filepath) async {
    if (kIsWeb) return null;

    final file = File(filepath);
    if (await file.exists()) {
      return file.readAsString();
    }
    return null;
  }

  Future<Map<String, dynamic>> getExportStats() async {
    final isar = await DatabaseService.instance;
    final books = await isar.books.count();
    final categories = await isar.categorys.count();
    final transactions = await isar.transactions.count();
    final budgets = await isar.budgets.count();

    return {
      'books': books,
      'categories': categories,
      'transactions': transactions,
      'budgets': budgets,
    };
  }
}
