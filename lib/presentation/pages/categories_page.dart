import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../utils/constants/app_constants.dart';
import '../../data/models/category.dart';
import '../providers/providers.dart';

class CategoriesPage extends ConsumerStatefulWidget {
  const CategoriesPage({super.key});

  @override
  ConsumerState<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends ConsumerState<CategoriesPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookId = ref.watch(currentBookIdProvider) ?? '';
    final incomeCategories = ref.watch(incomeCategoriesProvider(bookId));
    final expenseCategories = ref.watch(expenseCategoriesProvider(bookId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Expenses'),
            Tab(text: 'Income'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showCategoryDialog(
              context,
              _tabController.index == 0 ? TransactionType.expense : TransactionType.income,
            ),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCategoryList(expenseCategories, TransactionType.expense),
          _buildCategoryList(incomeCategories, TransactionType.income),
        ],
      ),
    );
  }

  Widget _buildCategoryList(List<Category> categories, TransactionType type) {
    if (categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.category_outlined, size: 80, color: AppColors.textHint),
            const SizedBox(height: AppDimensions.paddingM),
            Text('No ${type == TransactionType.expense ? 'expense' : 'income'} categories',
                style: const TextStyle(fontSize: 18, color: AppColors.textSecondary)),
            const SizedBox(height: AppDimensions.paddingL),
            ElevatedButton.icon(
              onPressed: () => _showCategoryDialog(context, type),
              icon: const Icon(Icons.add),
              label: const Text('Add Category'),
            ),
          ],
        ),
      );
    }

    return ReorderableListView.builder(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      itemCount: categories.length,
      onReorder: (oldIndex, newIndex) {
        if (newIndex > oldIndex) newIndex--;
        final items = [...categories];
        final item = items.removeAt(oldIndex);
        items.insert(newIndex, item);
        ref.read(categoriesProvider(ref.read(currentBookIdProvider) ?? '').notifier).reorderCategories(items);
      },
      itemBuilder: (context, index) => _buildCategoryCard(categories[index], type, Key(categories[index].uuid)),
    );
  }

  Widget _buildCategoryCard(Category category, TransactionType type, Key key) {
    return Dismissible(
      key: key,
      direction: category.uuid.startsWith('cat_') ? DismissDirection.none : DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.expense,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) => _confirmDelete(category),
      onDismissed: (direction) {
        ref.read(categoriesProvider(ref.read(currentBookIdProvider) ?? '').notifier).deleteCategory(category.uuid);
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: AppDimensions.paddingS),
        child: ListTile(
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Color(category.color).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(child: Text(category.iconCode, style: const TextStyle(fontSize: 24))),
          ),
          title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.w500)),
          subtitle: Text(
            category.uuid.startsWith('cat_') ? 'Default category' : 'Custom category',
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!category.uuid.startsWith('cat_')) ...[
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _showCategoryDialog(context, type, category: category),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppColors.expense),
                  onPressed: () async {
                    final confirmed = await _confirmDelete(category);
                    if (confirmed == true) {
                      ref.read(categoriesProvider(ref.read(currentBookIdProvider) ?? '').notifier).deleteCategory(category.uuid);
                    }
                  },
                ),
              ],
              const Icon(Icons.drag_handle),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(Category category) {
    if (category.uuid.startsWith('cat_')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Default categories cannot be deleted')),
      );
      return Future.value(false);
    }

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Are you sure you want to delete "${category.name}"? Transactions using this category will not be deleted.'),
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

  void _showCategoryDialog(BuildContext context, TransactionType type, {Category? category}) {
    final nameController = TextEditingController(text: category?.name ?? '');
    final iconController = TextEditingController(text: category?.iconCode ?? '📦');
    Color selectedColor = category != null ? Color(category.color) : AppColors.chartColors[0];
    final formKey = GlobalKey<FormState>();
    final isEditing = category != null;
    final bookId = ref.read(currentBookIdProvider) ?? '';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEditing ? 'Edit Category' : 'Add ${type == TransactionType.expense ? 'Expense' : 'Income'} Category'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Name', hintText: 'e.g., Food, Transport'),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Name is required';
                      if (value.length > 30) return 'Name is too long';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text('Icon'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: iconController,
                    decoration: const InputDecoration(hintText: 'Enter emoji', counterText: ''),
                    maxLength: 2,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Icon is required';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text('Color'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppColors.chartColors.map((color) {
                      final isSelected = color.value == selectedColor.value;
                      return GestureDetector(
                        onTap: () => setDialogState(() => selectedColor = color),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(8),
                            border: isSelected ? Border.all(color: Colors.black, width: 3) : null,
                          ),
                          child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                        ),
                      );
                    }).toList(),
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

                if (isEditing) {
                  category!.name = nameController.text;
                  category.iconCode = iconController.text;
                  category.color = selectedColor.value;
                  await ref.read(categoriesProvider(bookId).notifier).updateCategory(category);
                } else {
                  await ref.read(categoriesProvider(bookId).notifier).addCategory(
                    name: nameController.text,
                    iconCode: iconController.text,
                    color: selectedColor.value,
                    type: type,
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
