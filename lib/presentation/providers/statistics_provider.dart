import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import 'book_provider.dart';
import 'category_provider.dart';
import 'transaction_provider.dart';
import 'budget_provider.dart';

class CategoryStats {
  final Category category;
  final double amount;
  final double percentage;
  final int transactionCount;
  final double avgAmount;
  final List<Transaction> transactions;

  CategoryStats({
    required this.category,
    required this.amount,
    required this.percentage,
    required this.transactionCount,
    required this.avgAmount,
    required this.transactions,
  });
}

class ChartDataPoint {
  final String label;
  final double value;
  final ColorData? color;
  final String? iconCode;

  ChartDataPoint({
    required this.label,
    required this.value,
    this.color,
    this.iconCode,
  });
}

class ColorData {
  final int value;

  ColorData(this.value);

  int get hexValue => value;
}

final incomeStatsProvider = Provider.family<List<CategoryStats>, ({String bookId, int year, int month})>((ref, params) {
  final transactions = ref.watch(transactionsProvider(params)).valueOrNull ?? [];
  final categories = ref.watch(categoriesProvider(params.bookId)).valueOrNull ?? [];

  final incomeTransactions = transactions.where((t) {
    final category = categories.firstWhere(
      (c) => c.uuid == t.categoryId,
      orElse: () => Category()..type = TransactionType.expense,
    );
    return category.type == TransactionType.income;
  }).toList();

  final totalIncome = incomeTransactions.fold(0.0, (sum, t) => sum + t.amount);

  final categoryMap = <String, List<Transaction>>{};
  for (var t in incomeTransactions) {
    categoryMap.putIfAbsent(t.categoryId, () => []).add(t);
  }

  return categoryMap.entries.map((entry) {
    final category = categories.firstWhere(
      (c) => c.uuid == entry.key,
      orElse: () => Category()..name = 'Unknown',
    );
    final amount = entry.value.fold(0.0, (sum, t) => sum + t.amount);

    return CategoryStats(
      category: category,
      amount: amount,
      percentage: totalIncome > 0 ? (amount / totalIncome * 100) : 0,
      transactionCount: entry.value.length,
      avgAmount: entry.value.isNotEmpty ? amount / entry.value.length : 0,
      transactions: entry.value,
    );
  }).toList()..sort((a, b) => b.amount.compareTo(a.amount));
});

final expenseStatsProvider = Provider.family<List<CategoryStats>, ({String bookId, int year, int month})>((ref, params) {
  final transactions = ref.watch(transactionsProvider(params)).valueOrNull ?? [];
  final categories = ref.watch(categoriesProvider(params.bookId)).valueOrNull ?? [];

  final expenseTransactions = transactions.where((t) {
    final category = categories.firstWhere(
      (c) => c.uuid == t.categoryId,
      orElse: () => Category()..type = TransactionType.expense,
    );
    return category.type == TransactionType.expense;
  }).toList();

  final totalExpense = expenseTransactions.fold(0.0, (sum, t) => sum + t.amount);

  final categoryMap = <String, List<Transaction>>{};
  for (var t in expenseTransactions) {
    categoryMap.putIfAbsent(t.categoryId, () => []).add(t);
  }

  return categoryMap.entries.map((entry) {
    final category = categories.firstWhere(
      (c) => c.uuid == entry.key,
      orElse: () => Category()..name = 'Unknown',
    );
    final amount = entry.value.fold(0.0, (sum, t) => sum + t.amount);

    return CategoryStats(
      category: category,
      amount: amount,
      percentage: totalExpense > 0 ? (amount / totalExpense * 100) : 0,
      transactionCount: entry.value.length,
      avgAmount: entry.value.isNotEmpty ? amount / entry.value.length : 0,
      transactions: entry.value,
    );
  }).toList()..sort((a, b) => b.amount.compareTo(a.amount));
});

final incomeChartDataProvider = Provider.family<List<ChartDataPoint>, ({String bookId, int year, int month})>((ref, params) {
  final stats = ref.watch(incomeStatsProvider(params));
  return stats.map((s) => ChartDataPoint(
    label: s.category.name,
    value: s.amount,
    color: ColorData(s.category.color),
    iconCode: s.category.iconCode,
  )).toList();
});

final expenseChartDataProvider = Provider.family<List<ChartDataPoint>, ({String bookId, int year, int month})>((ref, params) {
  final stats = ref.watch(expenseStatsProvider(params));
  return stats.map((s) => ChartDataPoint(
    label: s.category.name,
    value: s.amount,
    color: ColorData(s.category.color),
    iconCode: s.category.iconCode,
  )).toList();
});

final topExpenseCategoriesProvider = Provider.family<List<CategoryStats>, ({String bookId, int year, int month, int limit})>((ref, params) {
  final stats = ref.watch(expenseStatsProvider((bookId: params.bookId, year: params.year, month: params.month)));
  return stats.take(params.limit).toList();
});

final categoryTrendProvider = FutureProvider.family<Map<String, List<double>>, ({String bookId, String categoryId, int months})>((ref, params) async {
  final bookId = params.bookId;
  if (bookId.isEmpty) return {};

  final now = DateTime.now();
  final repository = ref.read(transactionRepositoryProvider);
  final categoryRepo = ref.read(categoryRepositoryProvider);

  final trends = <String, List<double>>{};
  final monthsToFetch = params.months;

  for (var i = monthsToFetch - 1; i >= 0; i--) {
    final month = DateTime(now.year, now.month - i);
    final transactions = await repository.getTransactionsByMonth(bookId, month.year, month.month);
    
    for (var t in transactions) {
      if (t.categoryId == params.categoryId || params.categoryId.isEmpty) {
        trends.putIfAbsent(t.categoryId, () => []).add(t.amount);
      }
    }
  }

  return trends;
});

final spendingByDayOfWeekProvider = Provider.family<Map<int, double>, ({String bookId, int year, int month})>((ref, params) {
  final transactions = ref.watch(transactionsProvider(params)).valueOrNull ?? [];
  final categories = ref.watch(categoriesProvider(params.bookId)).valueOrNull ?? [];

  final dayTotals = <int, double>{};
  for (var i = 1; i <= 7; i++) {
    dayTotals[i] = 0;
  }

  for (var t in transactions) {
    final category = categories.firstWhere(
      (c) => c.uuid == t.categoryId,
      orElse: () => Category()..type = TransactionType.expense,
    );
    if (category.type == TransactionType.expense) {
      dayTotals[t.date.weekday] = (dayTotals[t.date.weekday] ?? 0) + t.amount;
    }
  }

  return dayTotals;
});

final spendingByDayOfMonthProvider = Provider.family<Map<int, double>, ({String bookId, int year, int month})>((ref, params) {
  final transactions = ref.watch(transactionsProvider(params)).valueOrNull ?? [];
  final categories = ref.watch(categoriesProvider(params.bookId)).valueOrNull ?? [];

  final dayTotals = <int, double>{};
  
  for (var t in transactions) {
    final category = categories.firstWhere(
      (c) => c.uuid == t.categoryId,
      orElse: () => Category()..type = TransactionType.expense,
    );
    if (category.type == TransactionType.expense) {
      dayTotals[t.date.day] = (dayTotals[t.date.day] ?? 0) + t.amount;
    }
  }

  return dayTotals;
});

final avgTransactionByCategoryProvider = Provider.family<double, ({String bookId, String categoryId, int year, int month})>((ref, params) {
  final transactions = ref.watch(transactionsProvider((bookId: params.bookId, year: params.year, month: params.month))).valueOrNull ?? [];

  final categoryTransactions = transactions.where((t) => t.categoryId == params.categoryId).toList();
  if (categoryTransactions.isEmpty) return 0;

  final total = categoryTransactions.fold(0.0, (sum, t) => sum + t.amount);
  return total / categoryTransactions.length;
});

final monthOverMonthComparisonProvider = Provider.family<Map<String, ({double current, double previous, double change})>, ({String bookId, int year, int month})>((ref, params) async {
  final repository = ref.read(transactionRepositoryProvider);
  final categories = await ref.read(categoryRepositoryProvider).getCategoriesByBook(params.bookId);

  final currentMonth = params.month;
  final prevMonth = currentMonth == 1 ? 12 : currentMonth - 1;
  final currentYear = params.year;
  final prevYear = currentMonth == 1 ? params.year - 1 : params.year;

  final currentTransactions = await repository.getTransactionsByMonth(params.bookId, currentYear, currentMonth);
  final prevTransactions = await repository.getTransactionsByMonth(params.bookId, prevYear, prevMonth);

  final comparison = <String, ({double current, double previous, double change})>{};

  for (var category in categories) {
    final currentTotal = currentTransactions
        .where((t) => t.categoryId == category.uuid)
        .fold(0.0, (sum, t) => sum + t.amount);
    
    final prevTotal = prevTransactions
        .where((t) => t.categoryId == category.uuid)
        .fold(0.0, (sum, t) => sum + t.amount);

    comparison[category.uuid] = (
      current: currentTotal,
      previous: prevTotal,
      change: prevTotal > 0 ? ((currentTotal - prevTotal) / prevTotal * 100) : 0,
    );
  }

  return comparison;
});

final biggestSpendProvider = Provider.family<Transaction?, ({String bookId, int year, int month})>((ref, params) {
  final transactions = ref.watch(transactionsProvider(params)).valueOrNull ?? [];
  final categories = ref.watch(categoriesProvider(params.bookId)).valueOrNull ?? [];

  Transaction? biggest;
  double maxAmount = 0;

  for (var t in transactions) {
    final category = categories.firstWhere(
      (c) => c.uuid == t.categoryId,
      orElse: () => Category()..type = TransactionType.expense,
    );
    if (category.type == TransactionType.expense && t.amount > maxAmount) {
      maxAmount = t.amount;
      biggest = t;
    }
  }

  return biggest;
});

final mostFrequentCategoryProvider = Provider.family<Category?, ({String bookId, int year, int month})>((ref, params) {
  final transactions = ref.watch(transactionsProvider(params)).valueOrNull ?? [];
  final categories = ref.watch(categoriesProvider(params.bookId)).valueOrNull ?? [];

  final countMap = <String, int>{};
  for (var t in transactions) {
    countMap[t.categoryId] = (countMap[t.categoryId] ?? 0) + 1;
  }

  if (countMap.isEmpty) return null;

  final maxEntry = countMap.entries.reduce((a, b) => a.value > b.value ? a : b);
  return categories.cast<Category?>().firstWhere(
    (c) => c?.uuid == maxEntry.key,
    orElse: () => null,
  );
});

class SummaryReport {
  final double totalIncome;
  final double totalExpense;
  final double balance;
  final int transactionCount;
  final double avgDailyExpense;
  final String topExpenseCategory;
  final double topExpenseAmount;
  final int budgetExceededCount;
  final double highestTransaction;
  final double lowestTransaction;

  SummaryReport({
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
    required this.transactionCount,
    required this.avgDailyExpense,
    required this.topExpenseCategory,
    required this.topExpenseAmount,
    required this.budgetExceededCount,
    required this.highestTransaction,
    required this.lowestTransaction,
  });
}

final summaryReportProvider = Provider.family<SummaryReport, ({String bookId, int year, int month})>((ref, params) {
  final stats = ref.watch(monthlyStatsProvider(params));
  final expenseStats = ref.watch(expenseStatsProvider(params));
  final budgetProgress = ref.watch(budgetProgressListProvider(params));
  final transactions = ref.watch(transactionsProvider(params)).valueOrNull ?? [];

  final expenseTransactions = transactions.where((t) {
    final category = ref.watch(categoryByIdProvider((bookId: params.bookId, categoryId: t.categoryId)));
    return category?.type == TransactionType.expense;
  }).toList();

  double highest = 0;
  double lowest = double.infinity;

  for (var t in expenseTransactions) {
    if (t.amount > highest) highest = t.amount;
    if (t.amount < lowest) lowest = t.amount;
  }

  return SummaryReport(
    totalIncome: stats.totalIncome,
    totalExpense: stats.totalExpense,
    balance: stats.balance,
    transactionCount: stats.transactionCount,
    avgDailyExpense: stats.totalExpense / DateTime(params.year, params.month + 1, 0).day,
    topExpenseCategory: expenseStats.isNotEmpty ? expenseStats.first.category.name : '',
    topExpenseAmount: expenseStats.isNotEmpty ? expenseStats.first.amount : 0,
    budgetExceededCount: budgetProgress.where((p) => p.isOverBudget).length,
    highestTransaction: highest,
    lowestTransaction: lowest == double.infinity ? 0 : lowest,
  );
});

final currentMonthSummaryReportProvider = Provider<SummaryReport>((ref) {
  final params = ref.watch(currentMonthParamsProvider);
  if (params.bookId.isEmpty) {
    return SummaryReport(
      totalIncome: 0,
      totalExpense: 0,
      balance: 0,
      transactionCount: 0,
      avgDailyExpense: 0,
      topExpenseCategory: '',
      topExpenseAmount: 0,
      budgetExceededCount: 0,
      highestTransaction: 0,
      lowestTransaction: 0,
    );
  }
  return ref.watch(summaryReportProvider(params));
});
