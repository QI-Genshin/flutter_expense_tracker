import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/transaction.dart';
import '../../data/models/category.dart';
import '../../data/repositories/transaction_repository.dart';
import 'book_provider.dart';
import 'category_provider.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository();
});

class TransactionsNotifier extends FamilyAsyncNotifier<List<Transaction>, ({String bookId, int year, int month})> {
  @override
  Future<List<Transaction>> build(({
    required String bookId,
    required int year,
    required int month,
  }) arg) async {
    return _fetchTransactions();
  }

  Future<List<Transaction>> _fetchTransactions() async {
    final repository = ref.read(transactionRepositoryProvider);
    return repository.getTransactionsByMonth(arg.bookId, arg.year, arg.month);
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchTransactions());
  }

  Future<Transaction?> addTransaction({
    required String categoryId,
    required double amount,
    required DateTime date,
    String? note,
    List<String>? tags,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(transactionRepositoryProvider);
      final transaction = Transaction.create(
        uuid: DateTime.now().millisecondsSinceEpoch.toString(),
        bookId: arg.bookId,
        categoryId: categoryId,
        amount: amount,
        date: date,
        note: note,
        tags: tags ?? [],
        createdAt: DateTime.now(),
      );
      await repository.saveTransaction(transaction);
      return repository.getTransactionsByMonth(arg.bookId, arg.year, arg.month);
    });
    return state.valueOrNull?.last;
  }

  Future<void> updateTransaction(Transaction transaction) async {
    transaction.updatedAt = DateTime.now();
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(transactionRepositoryProvider);
      await repository.saveTransaction(transaction);
      return repository.getTransactionsByMonth(arg.bookId, arg.year, arg.month);
    });
  }

  Future<void> deleteTransaction(String uuid) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(transactionRepositoryProvider);
      await repository.deleteTransactionByUuid(uuid);
      return repository.getTransactionsByMonth(arg.bookId, arg.year, arg.month);
    });
  }
}

final transactionsProvider = AsyncNotifierProvider.family<TransactionsNotifier, List<Transaction>, ({
  String bookId,
  int year,
  int month,
})>(() {
  return TransactionsNotifier();
});

final selectedMonthProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month);
});

final currentBookTransactionsProvider = FutureProvider<List<Transaction>>((ref) async {
  final bookId = ref.watch(currentBookIdProvider) ?? '';
  if (bookId.isEmpty) return [];
  
  final month = ref.watch(selectedMonthProvider);
  final repository = ref.read(transactionRepositoryProvider);
  return repository.getTransactionsByMonth(bookId, month.year, month.month);
});

final currentMonthParamsProvider = Provider<({String bookId, int year, int month})>((ref) {
  final bookId = ref.watch(currentBookIdProvider) ?? '';
  final month = ref.watch(selectedMonthProvider);
  return (bookId: bookId, year: month.year, month: month.month);
});

final filteredTransactionsProvider = Provider.family<List<Transaction>, TransactionFilter>((ref, filter) {
  final params = ref.watch(currentMonthParamsProvider);
  if (params.bookId.isEmpty) return [];
  
  final transactions = ref.watch(transactionsProvider(params)).valueOrNull ?? [];
  
  return transactions.where((t) {
    if (filter.categoryIds != null && filter.categoryIds!.isNotEmpty) {
      if (!filter.categoryIds!.contains(t.categoryId)) return false;
    }
    if (filter.type != null) {
      final categories = ref.watch(currentBookCategoriesProvider);
      final category = categories.firstWhere(
        (c) => c.uuid == t.categoryId,
        orElse: () => Category()..type = TransactionType.expense,
      );
      if (category.type != filter.type) return false;
    }
    if (filter.minAmount != null && t.amount < filter.minAmount!) return false;
    if (filter.maxAmount != null && t.amount > filter.maxAmount!) return false;
    if (filter.startDate != null && t.date.isBefore(filter.startDate!)) return false;
    if (filter.endDate != null && t.date.isAfter(filter.endDate!)) return false;
    if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) {
      final query = filter.searchQuery!.toLowerCase();
      final note = t.note?.toLowerCase() ?? '';
      final tags = t.tags.join(' ').toLowerCase();
      if (!note.contains(query) && !tags.contains(query)) return false;
    }
    return true;
  }).toList();
});

class TransactionFilter {
  final List<String>? categoryIds;
  final TransactionType? type;
  final double? minAmount;
  final double? maxAmount;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? searchQuery;

  const TransactionFilter({
    this.categoryIds,
    this.type,
    this.minAmount,
    this.maxAmount,
    this.startDate,
    this.endDate,
    this.searchQuery,
  });

  TransactionFilter copyWith({
    List<String>? categoryIds,
    TransactionType? type,
    double? minAmount,
    double? maxAmount,
    DateTime? startDate,
    DateTime? endDate,
    String? searchQuery,
  }) {
    return TransactionFilter(
      categoryIds: categoryIds ?? this.categoryIds,
      type: type ?? this.type,
      minAmount: minAmount ?? this.minAmount,
      maxAmount: maxAmount ?? this.maxAmount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

final transactionFilterProvider = StateProvider<TransactionFilter>((ref) {
  return const TransactionFilter();
});

class MonthlyStats {
  final double totalIncome;
  final double totalExpense;
  final double balance;
  final int transactionCount;
  final Map<String, double> categoryTotals;
  final Map<String, double> categoryPercentages;

  MonthlyStats({
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
    required this.transactionCount,
    required this.categoryTotals,
    required this.categoryPercentages,
  });
}

final monthlyStatsProvider = Provider.family<MonthlyStats, ({String bookId, int year, int month})>((ref, params) {
  final transactions = ref.watch(transactionsProvider(params)).valueOrNull ?? [];
  final categories = ref.watch(categoriesProvider(params.bookId)).valueOrNull ?? [];

  double totalIncome = 0;
  double totalExpense = 0;
  final Map<String, double> categoryTotals = {};
  final Map<String, double> incomeTotals = {};
  final Map<String, double> expenseTotals = {};

  for (var t in transactions) {
    final category = categories.firstWhere(
      (c) => c.uuid == t.categoryId,
      orElse: () => Category()..type = TransactionType.expense,
    );

    if (category.type == TransactionType.income) {
      totalIncome += t.amount;
      incomeTotals[t.categoryId] = (incomeTotals[t.categoryId] ?? 0) + t.amount;
    } else {
      totalExpense += t.amount;
      expenseTotals[t.categoryId] = (expenseTotals[t.categoryId] ?? 0) + t.amount;
    }
    categoryTotals[t.categoryId] = (categoryTotals[t.categoryId] ?? 0) + t.amount;
  }

  categoryTotals.forEach((key, value) {
    categoryTotals[key] = (value / (totalIncome + totalExpense)) * 100;
  });

  return MonthlyStats(
    totalIncome: totalIncome,
    totalExpense: totalExpense,
    balance: totalIncome - totalExpense,
    transactionCount: transactions.length,
    categoryTotals: categoryTotals,
    categoryPercentages: categoryTotals,
  );
});

final currentMonthStatsProvider = Provider<MonthlyStats>((ref) {
  final params = ref.watch(currentMonthParamsProvider);
  if (params.bookId.isEmpty) {
    return MonthlyStats(
      totalIncome: 0,
      totalExpense: 0,
      balance: 0,
      transactionCount: 0,
      categoryTotals: {},
      categoryPercentages: {},
    );
  }
  return ref.watch(monthlyStatsProvider(params));
});

final incomeByCategoryProvider = Provider.family<Map<String, double>, String>((ref, bookId) {
  final params = (bookId: bookId, year: ref.watch(selectedMonthProvider).year, month: ref.watch(selectedMonthProvider).month);
  final stats = ref.watch(monthlyStatsProvider(params));
  final transactions = ref.watch(transactionsProvider(params)).valueOrNull ?? [];
  final categories = ref.watch(categoriesProvider(bookId)).valueOrNull ?? [];

  final incomeMap = <String, double>{};
  for (var t in transactions) {
    final category = categories.firstWhere(
      (c) => c.uuid == t.categoryId,
      orElse: () => Category()..type = TransactionType.expense,
    );
    if (category.type == TransactionType.income) {
      incomeMap[t.categoryId] = (incomeMap[t.categoryId] ?? 0) + t.amount;
    }
  }
  return incomeMap;
});

final expenseByCategoryProvider = Provider.family<Map<String, double>, String>((ref, bookId) {
  final params = (bookId: bookId, year: ref.watch(selectedMonthProvider).year, month: ref.watch(selectedMonthProvider).month);
  final transactions = ref.watch(transactionsProvider(params)).valueOrNull ?? [];
  final categories = ref.watch(categoriesProvider(bookId)).valueOrNull ?? [];

  final expenseMap = <String, double>{};
  for (var t in transactions) {
    final category = categories.firstWhere(
      (c) => c.uuid == t.categoryId,
      orElse: () => Category()..type = TransactionType.expense,
    );
    if (category.type == TransactionType.expense) {
      expenseMap[t.categoryId] = (expenseMap[t.categoryId] ?? 0) + t.amount;
    }
  }
  return expenseMap;
});

final dailyTotalsProvider = Provider.family<Map<DateTime, ({double income, double expense})>, ({String bookId, int year, int month})>((ref, params) {
  final transactions = ref.watch(transactionsProvider(params)).valueOrNull ?? [];
  final categories = ref.watch(categoriesProvider(params.bookId)).valueOrNull ?? [];

  final dailyTotals = <DateTime, ({double income, double expense})>{};
  for (var t in transactions) {
    final date = DateTime(t.date.year, t.date.month, t.date.day);
    final category = categories.firstWhere(
      (c) => c.uuid == t.categoryId,
      orElse: () => Category()..type = TransactionType.expense,
    );

    final current = dailyTotals[date] ?? (income: 0, expense: 0);
    if (category.type == TransactionType.income) {
      dailyTotals[date] = (income: current.income + t.amount, expense: current.expense);
    } else {
      dailyTotals[date] = (income: current.income, expense: current.expense + t.amount);
    }
  }
  return dailyTotals;
});

final transactionsByDateProvider = Provider.family<Map<DateTime, List<Transaction>>, ({String bookId, int year, int month})>((ref, params) {
  final transactions = ref.watch(transactionsProvider(params)).valueOrNull ?? [];

  final grouped = <DateTime, List<Transaction>>{};
  for (var t in transactions) {
    final date = DateTime(t.date.year, t.date.month, t.date.day);
    grouped.putIfAbsent(date, () => []).add(t);
  }
  return grouped;
});

final yearToDateStatsProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, bookId) async {
  if (bookId.isEmpty) return {};
  
  final repository = ref.read(transactionRepositoryProvider);
  final now = DateTime.now();
  final transactions = await repository.getTransactionsByYear(bookId, now.year);
  final categories = await ref.read(categoryRepositoryProvider).getCategoriesByBook(bookId);

  double totalIncome = 0;
  double totalExpense = 0;

  for (var t in transactions) {
    final category = categories.firstWhere(
      (c) => c.uuid == t.categoryId,
      orElse: () => Category()..type = TransactionType.expense,
    );
    if (category.type == TransactionType.income) {
      totalIncome += t.amount;
    } else {
      totalExpense += t.amount;
    }
  }

  return {
    'year': now.year,
    'totalIncome': totalIncome,
    'totalExpense': totalExpense,
    'balance': totalIncome - totalExpense,
    'transactionCount': transactions.length,
    'avgDailyExpense': totalExpense / now.day,
    'avgMonthlyExpense': totalExpense / now.day * 30,
  };
});
