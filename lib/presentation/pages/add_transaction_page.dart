import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../utils/constants/app_constants.dart';
import '../../utils/extensions/date_utils.dart' as app_date;
import '../../utils/extensions/currency_utils.dart';
import '../../data/models/transaction.dart';
import '../../data/models/category.dart';
import '../providers/providers.dart';

class AddTransactionPage extends ConsumerStatefulWidget {
  final Transaction? editTransaction;

  const AddTransactionPage({super.key, this.editTransaction});

  @override
  ConsumerState<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends ConsumerState<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late TransactionType _selectedType;
  Category? _selectedCategory;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  bool get isEditing => widget.editTransaction != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _amountController.text = widget.editTransaction!.amount.toString();
      _noteController.text = widget.editTransaction!.note ?? '';
      _selectedDate = widget.editTransaction!.date;
    }
    _selectedType = TransactionType.expense;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookId = ref.watch(currentBookIdProvider) ?? '';
    final incomeCategories = ref.watch(incomeCategoriesProvider(bookId));
    final expenseCategories = ref.watch(expenseCategoriesProvider(bookId));
    final categories = _selectedType == TransactionType.income ? incomeCategories : expenseCategories;
    final currencySymbol = ref.watch(currencySymbolProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Transaction' : 'Add Transaction'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.expense),
              onPressed: _confirmDelete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppDimensions.paddingM),
          children: [
            _buildTypeSelector(),
            const SizedBox(height: AppDimensions.paddingL),
            _buildAmountInput(currencySymbol),
            const SizedBox(height: AppDimensions.paddingL),
            _buildCategorySelector(categories),
            const SizedBox(height: AppDimensions.paddingL),
            _buildDateSelector(),
            const SizedBox(height: AppDimensions.paddingL),
            _buildNoteInput(),
            const SizedBox(height: AppDimensions.paddingXL),
            _buildSaveButton(currencySymbol),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.divider,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TypeButton(
              label: 'Expense',
              isSelected: _selectedType == TransactionType.expense,
              color: AppColors.expense,
              onTap: () => setState(() {
                _selectedType = TransactionType.expense;
                _selectedCategory = null;
              }),
            ),
          ),
          Expanded(
            child: _TypeButton(
              label: 'Income',
              isSelected: _selectedType == TransactionType.income,
              color: AppColors.income,
              onTap: () => setState(() {
                _selectedType = TransactionType.income;
                _selectedCategory = null;
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountInput(String currencySymbol) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Amount',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: AppDimensions.paddingS),
        TextFormField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            prefixText: '$currencySymbol ',
            prefixStyle: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: _selectedType == TransactionType.income ? AppColors.income : AppColors.expense,
            ),
            hintText: '0.00',
            errorStyle: const TextStyle(color: AppColors.expense),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter an amount';
            }
            final amount = double.tryParse(value);
            if (amount == null) {
              return 'Please enter a valid number';
            }
            if (amount <= 0) {
              return 'Amount must be greater than 0';
            }
            if (amount > 999999999) {
              return 'Amount is too large';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildCategorySelector(List<Category> categories) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Category',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            if (_selectedCategory == null)
              const Text(
                'Required',
                style: TextStyle(color: AppColors.expense, fontSize: 12),
              ),
          ],
        ),
        const SizedBox(height: AppDimensions.paddingS),
        if (categories.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(AppDimensions.paddingM),
              child: Text(
                'No categories available. Please create one first.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          )
        else
          Wrap(
            spacing: AppDimensions.paddingS,
            runSpacing: AppDimensions.paddingS,
            children: categories.map((category) {
              final isSelected = _selectedCategory?.uuid == category.uuid;
              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = category),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingM,
                    vertical: AppDimensions.paddingS,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? Color(category.color).withOpacity(0.2) : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                    border: Border.all(
                      color: isSelected ? Color(category.color) : AppColors.border,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(category.iconCode, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Text(
                        category.name,
                        style: TextStyle(
                          color: isSelected ? Color(category.color) : AppColors.textPrimary,
                          fontWeight: isSelected ? FontWeight.w600 : null,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildDateSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Date',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: AppDimensions.paddingS),
        InkWell(
          onTap: _selectDate,
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          child: Container(
            padding: const EdgeInsets.all(AppDimensions.paddingM),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: AppColors.primary),
                const SizedBox(width: 12),
                Text(
                  app_date.DateUtils.formatDateFull(_selectedDate),
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNoteInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Note (optional)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: AppDimensions.paddingS),
        TextFormField(
          controller: _noteController,
          maxLines: 3,
          maxLength: 500,
          decoration: const InputDecoration(
            hintText: 'Add a note...',
            counterText: '',
          ),
          validator: (value) {
            if (value != null && value.length > 500) {
              return 'Note is too long (max 500 characters)';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildSaveButton(String currencySymbol) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : () => _saveTransaction(currencySymbol),
        style: ElevatedButton.styleFrom(
          backgroundColor: _selectedType == TransactionType.income ? AppColors.income : AppColors.expense,
        ),
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
                isEditing ? 'Update Transaction' : 'Save Transaction',
                style: const TextStyle(fontSize: 18),
              ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  Future<void> _saveTransaction(String currencySymbol) async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a category'),
          backgroundColor: AppColors.expense,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final bookId = ref.read(currentBookIdProvider);
      if (bookId == null) throw Exception('No book selected');

      final params = ref.read(currentMonthParamsProvider);

      if (isEditing) {
        widget.editTransaction!
          ..categoryId = _selectedCategory!.uuid
          ..amount = double.parse(_amountController.text)
          ..date = _selectedDate
          ..note = _noteController.text.isEmpty ? null : _noteController.text
          ..updatedAt = DateTime.now();

        await ref.read(transactionsProvider(params).notifier).updateTransaction(widget.editTransaction!);
      } else {
        await ref.read(transactionsProvider(params).notifier).addTransaction(
          categoryId: _selectedCategory!.uuid,
          amount: double.parse(_amountController.text),
          date: _selectedDate,
          note: _noteController.text.isEmpty ? null : _noteController.text,
        );
      }

      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.expense,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text('Are you sure you want to delete this transaction?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteTransaction();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.expense),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteTransaction() async {
    if (widget.editTransaction == null) return;

    setState(() => _isLoading = true);

    try {
      final params = ref.read(currentMonthParamsProvider);
      await ref.read(transactionsProvider(params).notifier).deleteTransaction(widget.editTransaction!.uuid);

      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.expense,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingM),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(AppDimensions.radiusM - 2),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
