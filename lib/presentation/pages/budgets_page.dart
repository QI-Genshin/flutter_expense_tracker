import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../utils/constants/app_constants.dart';
import '../../utils/extensions/currency_utils.dart';
import '../../data/models/budget.dart';
import '../providers/providers.dart';
import '../widgets/month_selector.dart';

class BudgetsPage extends ConsumerWidget {
  const BudgetsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params = ref.watch(currentMonthBudgetParamsProvider);
    final budgetsAsync = ref.watch(budgetsProvider(params));
    final progressList = ref.watch(budgetProgressListProvider(params));
    final currencySymbol = ref.watch(currencySymbolProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Budgets'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showBudgetDialog(context, ref),
          ),
        ],
      ),
      body: Column(
        children: [
          MonthSelector(
            selectedMonth: ref.watch(selectedMonthProvider),
            onPrevious: () {
              final current = ref.read(selectedMonthProvider);
              ref.read(selectedMonthProvider.notifier).state = DateTime(current.year, current.month - 1);
            },
            onNext: () {
              final current = ref.read(selectedMonthProvider);
              ref.read(selectedMonthProvider.notifier).state = DateTime(current.year, current.month + 1);
            },
            onTap: () {},
          ),
          _buildOverallProgress(progressList, currencySymbol),
          Expanded(
            child: budgetsAsync.when(
              data: (budgets) {
                if (budgets.isEmpty) {
                  return _buildEmptyState(context, ref);
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(AppDimensions.paddingM),
                  itemCount: progressList.length,
                  itemBuilder: (context, index) => _buildBudgetCard(context, ref, progressList[index], currencySymbol),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverallProgress(List<BudgetProgress> progressList, String currencySymbol) {
    final totalBudget = progressList.fold(0.0, (sum, p) => sum + p.budget.amount);
    final totalSpent = progressList.fold(0.0, (sum, p) => sum + p.spent);
    final percentage = totalBudget > 0 ? (totalSpent / totalBudget * 100) : 0.0;
    final remaining = totalBudget - totalSpent;

    Color progressColor = AppColors.income;
    if (percentage >= 100) {
      progressColor = AppColors.expense;
    } else if (percentage >= 80) {
      progressColor = AppColors.warning;
    }

    return Container(
      margin: const EdgeInsets.all(AppDimensions.paddingM),
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: progressColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: progressColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Overall Budget', style: TextStyle(fontWeight: FontWeight.w600)),
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: TextStyle(fontWeight: FontWeight.bold, color: progressColor),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (percentage / 100).clamp(0.0, 1.0),
              minHeight: 12,
              backgroundColor: AppColors.divider,
              valueColor: AlwaysStoppedAnimation(progressColor),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Spent', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  Text(CurrencyUtils.format(totalSpent, symbol: currencySymbol),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Remaining', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  Text(
                    CurrencyUtils.format(remaining, symbol: currencySymbol),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: remaining >= 0 ? AppColors.income : AppColors.expense,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.account_balance_wallet_outlined, size: 80, color: AppColors.textHint),
          const SizedBox(height: AppDimensions.paddingM),
          const Text('No budgets set', style: TextStyle(fontSize: 18, color: AppColors.textSecondary)),
          const SizedBox(height: AppDimensions.paddingS),
          const Text('Set budgets to track your spending goals',
              style: TextStyle(color: AppColors.textHint), textAlign: TextAlign.center),
          const SizedBox(height: AppDimensions.paddingL),
          ElevatedButton.icon(
            onPressed: () => _showBudgetDialog(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('Add Budget'),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(BuildContext context, WidgetRef ref, BudgetProgress progress, String currencySymbol) {
    Color statusColor = AppColors.income;
    IconData statusIcon = Icons.check_circle;

    if (progress.isOverBudget) {
      statusColor = AppColors.expense;
      statusIcon = Icons.error;
    } else if (progress.isWarning) {
      statusColor = AppColors.warning;
      statusIcon = Icons.warning;
    }

    return Dismissible(
      key: Key(progress.budget.uuid),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.expense,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) => _confirmDelete(context, progress),
      onDismissed: (direction) {
        ref.read(budgetsProvider(ref.watch(currentMonthBudgetParamsProvider)).notifier).deleteBudget(progress.budget.uuid);
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: AppDimensions.paddingM),
        child: InkWell(
          onTap: () => _showBudgetDialog(context, ref, budget: progress.budget),
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingM),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Color(progress.category.color).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(child: Text(progress.category.iconCode, style: const TextStyle(fontSize: 24))),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(progress.category.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                              const SizedBox(width: 8),
                              Icon(statusIcon, color: statusColor, size: 18),
                            ],
                          ),
                          Text(
                            progress.isOverBudget
                                ? 'Over budget by ${CurrencyUtils.format(progress.spent - progress.budget.amount, symbol: currencySymbol)}'
                                : '${CurrencyUtils.format(progress.remaining, symbol: currencySymbol)} remaining',
                            style: TextStyle(fontSize: 12, color: statusColor),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        switch (value) {
                          case 'edit':
                            _showBudgetDialog(context, ref, budget: progress.budget);
                            break;
                          case 'delete':
                            _confirmDelete(context, progress).then((confirmed) {
                              if (confirmed == true) {
                                ref.read(budgetsProvider(ref.watch(currentMonthBudgetParamsProvider)).notifier).deleteBudget(progress.budget.uuid);
                              }
                            });
                            break;
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit), SizedBox(width: 8), Text('Edit')])),
                        const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, color: AppColors.expense), SizedBox(width: 8), Text('Delete', style: TextStyle(color: AppColors.expense))])),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.paddingM),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(CurrencyUtils.format(progress.spent, symbol: currencySymbol),
                        style: TextStyle(fontWeight: FontWeight.w600, color: statusColor)),
                    Text('of ${CurrencyUtils.format(progress.budget.amount, symbol: currencySymbol)}',
                        style: const TextStyle(color: AppColors.textSecondary)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (progress.percentage / 100).clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: AppColors.divider,
                    valueColor: AlwaysStoppedAnimation(statusColor),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, BudgetProgress progress) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Budget'),
        content: Text('Are you sure you want to delete the budget for "${progress.category.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.expense),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showBudgetDialog(BuildContext context, WidgetRef ref, {Budget? budget}) {
    final amountController = TextEditingController(text: budget?.amount.toString() ?? '');
    final bookId = ref.read(currentBookIdProvider) ?? '';
    final expenseCategories = ref.watch(expenseCategoriesProvider(bookId));
    final existingBudgets = ref.watch(budgetsProvider(ref.watch(currentMonthBudgetParamsProvider))).valueOrNull ?? [];
    final existingCategoryIds = existingBudgets.map((b) => b.categoryId).toSet();

    String? selectedCategoryId = budget?.categoryId;
    final formKey = GlobalKey<FormState>();
    final isEditing = budget != null;

    final availableCategories = expenseCategories.where((c) =>
      !existingCategoryIds.contains(c.uuid) || c.uuid == selectedCategoryId
    ).toList();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEditing ? 'Edit Budget' : 'Add Budget'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isEditing) ...[
                    const Text('Category'),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: selectedCategoryId,
                      decoration: const InputDecoration(hintText: 'Select category'),
                      items: availableCategories.map((c) {
                        return DropdownMenuItem(
                          value: c.uuid,
                          child: Row(
                            children: [
                              Text(c.iconCode),
                              const SizedBox(width: 8),
                              Text(c.name),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() => selectedCategoryId = value);
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Please select a category';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Text(expenseCategories.firstWhere((c) => c.uuid == budget.categoryId, orElse: () => expenseCategories.first).iconCode,
                              style: const TextStyle(fontSize: 24)),
                          const SizedBox(width: 8),
                          Text(expenseCategories.firstWhere((c) => c.uuid == budget.categoryId, orElse: () => expenseCategories.first).name),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Budget Amount',
                      prefixText: '${ref.read(currencySymbolProvider)} ',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Amount is required';
                      final amount = double.tryParse(value);
                      if (amount == null) return 'Please enter a valid number';
                      if (amount <= 0) return 'Amount must be greater than 0';
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final params = ref.read(currentMonthBudgetParamsProvider);

                if (isEditing) {
                  budget!.amount = double.parse(amountController.text);
                  await ref.read(budgetsProvider(params).notifier).updateBudget(budget);
                } else {
                  await ref.read(budgetsProvider(params).notifier).addBudget(
                    categoryId: selectedCategoryId!,
                    amount: double.parse(amountController.text),
                  );
                }
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(isEditing ? 'Save' : 'Add'),
            ),
          ],
        ),
      ),
    );
  }
}
