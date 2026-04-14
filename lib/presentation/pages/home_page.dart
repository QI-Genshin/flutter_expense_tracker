import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../utils/constants/app_constants.dart';
import '../../utils/extensions/currency_utils.dart';
import '../../utils/extensions/date_utils.dart' as app_date;
import '../providers/providers.dart';
import '../../data/models/transaction.dart';
import '../../data/models/category.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/month_selector.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeApp();
    });
  }

  Future<void> _initializeApp() async {
    await ref.read(booksProvider.notifier).initializeDefaultBook();
    final bookId = ref.read(currentBookIdProvider);
    if (bookId != null) {
      await ref.read(categoriesProvider(bookId).notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 600;

    return Scaffold(
      appBar: _buildAppBar(context),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: isWideScreen ? _buildWideLayout(context) : _buildNarrowLayout(context),
      ),
      floatingActionButton: _buildFAB(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final currentBook = ref.watch(currentBookProvider);
    final booksAsync = ref.watch(booksProvider);

    return AppBar(
      title: InkWell(
        onTap: () => _showBookSelector(context),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(currentBook?.name ?? 'Select Book'),
            const Icon(Icons.arrow_drop_down, size: 20),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () => _showSearchDialog(context),
        ),
        booksAsync.when(
          data: (books) => books.length > 1
              ? IconButton(
                  icon: const Icon(Icons.swap_horiz),
                  onPressed: () => _showBookSelector(context),
                )
              : const SizedBox.shrink(),
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildNarrowLayout(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildMonthSelector()),
        SliverToBoxAdapter(child: _buildSummarySection()),
        SliverToBoxAdapter(child: _buildQuickActions()),
        SliverToBoxAdapter(child: _buildTransactionsHeader()),
        _buildTransactionsList(),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildWideLayout(BuildContext context) {
    final stats = ref.watch(currentMonthStatsProvider);
    final transactions = ref.watch(transactionsProvider(ref.watch(currentMonthParamsProvider))).valueOrNull ?? [];

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildMonthSelector()),
              SliverToBoxAdapter(child: _buildTransactionsHeader()),
              _buildTransactionsList(),
            ],
          ),
        ),
        Container(
          width: 1,
          color: AppColors.divider,
        ),
        Expanded(
          flex: 2,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildSummarySection()),
              SliverToBoxAdapter(child: _buildQuickActions()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMonthSelector() {
    final selectedMonth = ref.watch(selectedMonthProvider);

    return MonthSelector(
      selectedMonth: selectedMonth,
      onPrevious: () {
        ref.read(selectedMonthProvider.notifier).state = DateTime(
          selectedMonth.year,
          selectedMonth.month - 1,
        );
      },
      onNext: () {
        ref.read(selectedMonthProvider.notifier).state = DateTime(
          selectedMonth.year,
          selectedMonth.month + 1,
        );
      },
      onTap: () => _showMonthPicker(context),
    );
  }

  Widget _buildSummarySection() {
    final stats = ref.watch(currentMonthStatsProvider);
    final currencySymbol = ref.watch(currencySymbolProvider);

    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      child: Column(
        children: [
          SummaryCard(
            title: 'Balance',
            amount: stats.balance,
            currencySymbol: currencySymbol,
            isHighlighted: true,
          ),
          const SizedBox(height: AppDimensions.paddingM),
          Row(
            children: [
              Expanded(
                child: SummaryCard(
                  title: 'Income',
                  amount: stats.totalIncome,
                  currencySymbol: currencySymbol,
                  type: SummaryType.income,
                  icon: Icons.arrow_downward,
                ),
              ),
              const SizedBox(width: AppDimensions.paddingM),
              Expanded(
                child: SummaryCard(
                  title: 'Expense',
                  amount: stats.totalExpense,
                  currencySymbol: currencySymbol,
                  type: SummaryType.expense,
                  icon: Icons.arrow_upward,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingM),
      child: Row(
        children: [
          Expanded(
            child: _QuickActionButton(
              icon: Icons.category,
              label: 'Categories',
              onTap: () => context.push('/categories'),
            ),
          ),
          const SizedBox(width: AppDimensions.paddingM),
          Expanded(
            child: _QuickActionButton(
              icon: Icons.account_balance_wallet,
              label: 'Budgets',
              onTap: () => context.push('/budgets'),
            ),
          ),
          const SizedBox(width: AppDimensions.paddingM),
          Expanded(
            child: _QuickActionButton(
              icon: Icons.bar_chart,
              label: 'Statistics',
              onTap: () => context.go('/statistics'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.paddingM,
        AppDimensions.paddingL,
        AppDimensions.paddingM,
        AppDimensions.paddingS,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Recent Transactions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextButton(
            onPressed: () => context.go('/statistics'),
            child: const Text('See All'),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsList() {
    final params = ref.watch(currentMonthParamsProvider);
    final transactionsAsync = ref.watch(transactionsProvider(params));

    return transactionsAsync.when(
      data: (transactions) {
        if (transactions.isEmpty) {
          return SliverToBoxAdapter(child: _buildEmptyState());
        }

        final grouped = _groupTransactionsByDate(transactions);
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final entries = grouped.entries.toList();
              if (index >= entries.length) return null;

              final entry = entries[index];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingM,
                      vertical: AppDimensions.paddingS,
                    ),
                    child: Text(
                      app_date.DateUtils.getRelativeDateString(entry.key),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ...entry.value.map((t) => _buildTransactionTile(t)),
                ],
              );
            },
            childCount: _groupTransactionsByDate(transactions).length,
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => SliverToBoxAdapter(
        child: Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildTransactionTile(Transaction transaction) {
    final bookId = ref.watch(currentBookIdProvider) ?? '';
    final categories = ref.watch(categoriesProvider(bookId)).valueOrNull ?? [];
    final category = categories.firstWhere(
      (c) => c.uuid == transaction.categoryId,
      orElse: () => Category(),
    );

    return TransactionTile(
      transaction: transaction,
      category: category,
      onTap: () => context.push('/add-transaction', extra: {'transaction': transaction}),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingXL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 80,
            color: AppColors.textHint,
          ),
          const SizedBox(height: AppDimensions.paddingM),
          const Text(
            'No transactions yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingS),
          const Text(
            'Tap the + button to add your first transaction',
            style: TextStyle(color: AppColors.textHint),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFAB(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => context.push('/add-transaction'),
      icon: const Icon(Icons.add),
      label: const Text('Add'),
    );
  }

  Map<DateTime, List<Transaction>> _groupTransactionsByDate(List<Transaction> transactions) {
    final grouped = <DateTime, List<Transaction>>{};
    for (var t in transactions) {
      final date = DateTime(t.date.year, t.date.month, t.date.day);
      grouped.putIfAbsent(date, () => []).add(t);
    }
    return grouped;
  }

  Future<void> _refreshData() async {
    final params = ref.read(currentMonthParamsProvider);
    if (params.bookId.isNotEmpty) {
      await ref.read(transactionsProvider(params).notifier).refresh();
    }
  }

  void _showBookSelector(BuildContext context) {
    final books = ref.read(booksProvider).valueOrNull ?? [];
    final currentBookId = ref.read(currentBookIdProvider);

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppDimensions.paddingM),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Book',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingM),
            ...books.map((book) => ListTile(
              leading: Icon(
                Icons.book,
                color: book.uuid == currentBookId ? AppColors.primary : null,
              ),
              title: Text(book.name),
              subtitle: Text(book.currency),
              trailing: book.isDefault
                  ? const Chip(label: Text('Default'), padding: EdgeInsets.zero)
                  : null,
              selected: book.uuid == currentBookId,
              onTap: () {
                ref.read(currentBookIdProvider.notifier).state = book.uuid;
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }

  void _showMonthPicker(BuildContext context) {
    final now = DateTime.now();
    final selectedMonth = ref.read(selectedMonthProvider);

    showModalBottomSheet(
      context: context,
      builder: (context) => SizedBox(
        height: 320,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              child: Text(
                'Select Month',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(AppDimensions.paddingM),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 1.5,
                ),
                itemCount: 12,
                itemBuilder: (context, index) {
                  final month = DateTime(now.year, index + 1);
                  final isSelected = month.month == selectedMonth.month && month.year == selectedMonth.year;

                  return Card(
                    color: isSelected ? AppColors.primary : null,
                    child: InkWell(
                      onTap: () {
                        ref.read(selectedMonthProvider.notifier).state = month;
                        Navigator.pop(context);
                      },
                      borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                      child: Center(
                        child: Text(
                          app_date.DateUtils.formatMonthShort(month),
                          style: TextStyle(
                            color: isSelected ? Colors.white : null,
                            fontWeight: isSelected ? FontWeight.bold : null,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Transactions'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search by note or tags...',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (value) {
            ref.read(transactionFilterProvider.notifier).state = TransactionFilter(searchQuery: value);
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(transactionFilterProvider.notifier).state = const TransactionFilter();
              Navigator.pop(context);
            },
            child: const Text('Clear'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingM),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primary, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
