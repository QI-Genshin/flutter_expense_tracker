import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/budget.dart';
import '../../data/models/category.dart';
import '../../data/repositories/budget_repository.dart';
import 'book_provider.dart';
import 'category_provider.dart';
import 'transaction_provider.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepository();
});

class BudgetsNotifier extends FamilyAsyncNotifier<List<Budget>, ({String bookId, int year, int month})> {
  @override
  Future<List<Budget>> build(({
    required String bookId,
    required int year,
    required int month,
  }) arg) async {
    return _fetchBudgets();
  }

  Future<List<Budget>> _fetchBudgets() async {
    final repository = ref.read(budgetRepositoryProvider);
    return repository.getBudgetsByMonth(arg.bookId, arg.year, arg.month);
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchBudgets());
  }

  Future<Budget?> addBudget({
    required String categoryId,
    required double amount,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(budgetRepositoryProvider);
      final budget = Budget.create(
        uuid: DateTime.now().millisecondsSinceEpoch.toString(),
        bookId: arg.bookId,
        categoryId: categoryId,
        amount: amount,
        month: arg.month,
        year: arg.year,
        createdAt: DateTime.now(),
      );
      await repository.saveBudget(budget);
      return repository.getBudgetsByMonth(arg.bookId, arg.year, arg.month);
    });
    return state.valueOrNull?.last;
  }

  Future<void> updateBudget(Budget budget) async {
    budget.updatedAt = DateTime.now();
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(budgetRepositoryProvider);
      await repository.saveBudget(budget);
      return repository.getBudgetsByMonth(arg.bookId, arg.year, arg.month);
    });
  }

  Future<void> deleteBudget(String uuid) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(budgetRepositoryProvider);
      await repository.deleteBudgetByUuid(uuid);
      return repository.getBudgetsByMonth(arg.bookId, arg.year, arg.month);
    });
  }

  Future<void> copyBudgetsFromPreviousMonth() async {
    final repository = ref.read(budgetRepositoryProvider);
    final prevMonth = arg.month == 1 ? 12 : arg.month - 1;
    final prevYear = arg.month == 1 ? arg.year - 1 : arg.year;

    await repository.copyBudgetsToNextMonth(
      arg.bookId,
      prevYear,
      prevMonth,
      arg.year,
      arg.month,
    );
    await refresh();
  }
}

final budgetsProvider = AsyncNotifierProvider.family<BudgetsNotifier, List<Budget>, ({
  String bookId,
  int year,
  int month,
})>(() {
  return BudgetsNotifier();
});

final currentMonthBudgetParamsProvider = Provider<({String bookId, int year, int month})>((ref) {
  final bookId = ref.watch(currentBookIdProvider) ?? '';
  final selectedMonth = ref.watch(selectedMonthProvider);
  return (bookId: bookId, year: selectedMonth.year, month: selectedMonth.month);
});

final currentBookBudgetsProvider = FutureProvider<List<Budget>>((ref) async {
  final params = ref.watch(currentMonthBudgetParamsProvider);
  if (params.bookId.isEmpty) return [];
  return ref.watch(budgetsProvider(params).future);
});

class BudgetProgress {
  final Budget budget;
  final Category category;
  final double spent;
  final double remaining;
  final double percentage;
  final bool isOverBudget;
  final bool isWarning;
  final BudgetStatus status;

  BudgetProgress({
    required this.budget,
    required this.category,
    required this.spent,
  }) : remaining = budget.amount - spent,
       percentage = budget.amount > 0 ? (spent / budget.amount * 100) : 0,
       isOverBudget = spent > budget.amount,
       isWarning = budget.amount > 0 && spent >= budget.amount * 0.8 && spent <= budget.amount,
       status = _calculateStatus(spent, budget.amount);

  static BudgetStatus _calculateStatus(double spent, double amount) {
    if (amount == 0) return BudgetStatus.noBudget;
    final pct = spent / amount;
    if (pct >= 1.0) return BudgetStatus.exceeded;
    if (pct >= 0.8) return BudgetStatus.warning;
    return BudgetStatus.normal;
  }
}

enum BudgetStatus { normal, warning, exceeded, noBudget }

final budgetProgressListProvider = Provider.family<List<BudgetProgress>, ({String bookId, int year, int month})>((ref, params) {
  final budgets = ref.watch(budgetsProvider(params)).valueOrNull ?? [];
  final categories = ref.watch(categoriesProvider(params.bookId)).valueOrNull ?? [];
  final expenseByCategory = ref.watch(expenseByCategoryProvider(params.bookId));

  return budgets.map((budget) {
    final category = categories.firstWhere(
      (c) => c.uuid == budget.categoryId,
      orElse: () => Category(),
    );
    final spent = expenseByCategory[budget.categoryId] ?? 0;

    return BudgetProgress(
      budget: budget,
      category: category,
      spent: spent,
    );
  }).toList();
});

final currentMonthBudgetProgressProvider = Provider<List<BudgetProgress>>((ref) {
  final params = ref.watch(currentMonthBudgetParamsProvider);
  if (params.bookId.isEmpty) return [];
  return ref.watch(budgetProgressListProvider(params));
});

final overBudgetCategoriesProvider = Provider.family<List<BudgetProgress>, ({String bookId, int year, int month})>((ref, params) {
  final progressList = ref.watch(budgetProgressListProvider(params));
  return progressList.where((p) => p.isOverBudget).toList();
});

final budgetAlertCountProvider = Provider<int>((ref) {
  final progressList = ref.watch(currentMonthBudgetProgressProvider);
  return progressList.where((p) => p.isOverBudget || p.isWarning).length;
});

final totalBudgetedProvider = Provider.family<double, ({String bookId, int year, int month})>((ref, params) {
  final budgets = ref.watch(budgetsProvider(params)).valueOrNull ?? [];
  return budgets.fold(0.0, (sum, b) => sum + b.amount);
});

final totalSpentProvider = Provider.family<double, ({String bookId, int year, int month})>((ref, params) {
  final expenseByCategory = ref.watch(expenseByCategoryProvider(params.bookId));
  return expenseByCategory.values.fold(0.0, (sum, amount) => sum + amount);
});

final overallBudgetProgressProvider = Provider.family<BudgetProgress, ({String bookId, int year, int month})>((ref, params) {
  final budgets = ref.watch(budgetsProvider(params)).valueOrNull ?? [];
  final totalBudgeted = budgets.fold(0.0, (sum, b) => sum + b.amount);
  final totalSpent = ref.watch(totalSpentProvider(params));

  return BudgetProgress(
    budget: Budget()
      ..uuid = 'overall'
      ..bookId = params.bookId
      ..categoryId = ''
      ..amount = totalBudgeted
      ..month = params.month
      ..year = params.year
      ..createdAt = DateTime.now(),
    category: Category()..name = 'Overall',
    spent: totalSpent,
  );
});

final budgetByCategoryProvider = Provider.family<Budget?, ({String bookId, String categoryId, int year, int month})>((ref, params) {
  final budgets = ref.watch(budgetsProvider((bookId: params.bookId, year: params.year, month: params.month))).valueOrNull ?? [];
  return budgets.cast<Budget?>().firstWhere(
    (b) => b?.categoryId == params.categoryId,
    orElse: () => null,
  );
});

final budgetHistoryProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, bookId) async {
  if (bookId.isEmpty) return [];
  
  final repository = ref.read(budgetRepositoryProvider);
  final budgets = await repository.getBudgetsByBook(bookId);

  final history = <Map<String, dynamic>>[];
  final yearMonthBudgets = <String, List<Budget>>{};

  for (var b in budgets) {
    final key = '${b.year}-${b.month.toString().padLeft(2, '0')}';
    yearMonthBudgets.putIfAbsent(key, () => []).add(b);
  }

  final sortedKeys = yearMonthBudgets.keys.toList()..sort((a, b) => b.compareTo(a));

  for (var key in sortedKeys.take(6)) {
    final monthBudgets = yearMonthBudgets[key]!;
    final totalBudget = monthBudgets.fold(0.0, (sum, b) => sum + b.amount);
    history.add({
      'key': key,
      'totalBudget': totalBudget,
      'budgetCount': monthBudgets.length,
    });
  }

  return history;
});

final categoryBudgetComparisonProvider = Provider.family<Map<String, ({double budget, double spent, double remaining})>, ({String bookId, int year, int month})>((ref, params) {
  final budgets = ref.watch(budgetsProvider(params)).valueOrNull ?? [];
  final expenseByCategory = ref.watch(expenseByCategoryProvider(params.bookId));

  final comparison = <String, ({double budget, double spent, double remaining})>{};

  for (var budget in budgets) {
    final spent = expenseByCategory[budget.categoryId] ?? 0;
    comparison[budget.categoryId] = (
      budget: budget.amount,
      spent: spent,
      remaining: budget.amount - spent,
    );
  }

  return comparison;
});
