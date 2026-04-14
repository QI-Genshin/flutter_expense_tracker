import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../utils/constants/app_constants.dart';
import '../../data/models/book.dart';
import '../providers/providers.dart';

class BooksPage extends ConsumerWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booksAsync = ref.watch(booksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Books'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showBookDialog(context, ref),
          ),
        ],
      ),
      body: booksAsync.when(
        data: (books) {
          if (books.isEmpty) {
            return _buildEmptyState(context, ref);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(AppDimensions.paddingM),
            itemCount: books.length,
            itemBuilder: (context, index) => _buildBookCard(context, ref, books[index]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.book_outlined, size: 80, color: AppColors.textHint),
          const SizedBox(height: AppDimensions.paddingM),
          const Text('No books yet', style: TextStyle(fontSize: 18, color: AppColors.textSecondary)),
          const SizedBox(height: AppDimensions.paddingL),
          ElevatedButton.icon(
            onPressed: () => _showBookDialog(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('Create Book'),
          ),
        ],
      ),
    );
  }

  Widget _buildBookCard(BuildContext context, WidgetRef ref, Book book) {
    final currentBookId = ref.watch(currentBookIdProvider);
    final isSelected = currentBookId == book.uuid;

    return Dismissible(
      key: Key(book.uuid),
      direction: book.isDefault ? DismissDirection.none : DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.expense,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) => _confirmDelete(context, book),
      onDismissed: (direction) {
        ref.read(booksProvider.notifier).deleteBook(book.uuid);
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: AppDimensions.paddingM),
        color: isSelected ? AppColors.primary.withOpacity(0.1) : null,
        child: InkWell(
          onTap: () {
            ref.read(currentBookIdProvider.notifier).state = book.uuid;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Switched to ${book.name}')),
            );
          },
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingM),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.book, color: isSelected ? Colors.white : AppColors.primary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(book.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          if (book.isDefault) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text('Default', style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ],
                      ),
                      if (book.description != null)
                        Text(book.description!, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      Text('Currency: ${book.currency}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        _showBookDialog(context, ref, book: book);
                        break;
                      case 'default':
                        ref.read(booksProvider.notifier).setDefaultBook(book.uuid);
                        break;
                      case 'delete':
                        _confirmDelete(context, book).then((confirmed) {
                          if (confirmed == true) {
                            ref.read(booksProvider.notifier).deleteBook(book.uuid);
                          }
                        });
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit), SizedBox(width: 8), Text('Edit')])),
                    if (!book.isDefault)
                      const PopupMenuItem(value: 'default', child: Row(children: [Icon(Icons.star), SizedBox(width: 8), Text('Set as Default')])),
                    if (!book.isDefault)
                      const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, color: AppColors.expense), SizedBox(width: 8), Text('Delete', style: TextStyle(color: AppColors.expense))])),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, Book book) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Book'),
        content: Text('Are you sure you want to delete "${book.name}"? All transactions, categories, and budgets in this book will be permanently deleted.'),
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

  void _showBookDialog(BuildContext context, WidgetRef ref, {Book? book}) {
    final nameController = TextEditingController(text: book?.name ?? '');
    final descController = TextEditingController(text: book?.description ?? '');
    final currencyController = TextEditingController(text: book?.currency ?? 'USD');
    final formKey = GlobalKey<FormState>();
    final isEditing = book != null;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Edit Book' : 'Create Book'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name', hintText: 'e.g., Personal, Business'),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Name is required';
                    if (value.length > 50) return 'Name is too long';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: 'Description (optional)'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: currencyController.text,
                  decoration: const InputDecoration(labelText: 'Currency'),
                  items: ref.read(supportedCurrenciesProvider).map((c) {
                    return DropdownMenuItem(value: c['code'], child: Text('${c['symbol']} - ${c['name']}'));
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) currencyController.text = value;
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

              if (isEditing) {
                book!.name = nameController.text;
                book.description = descController.text.isEmpty ? null : descController.text;
                book.currency = currencyController.text;
                await ref.read(booksProvider.notifier).updateBook(book);
              } else {
                await ref.read(booksProvider.notifier).addBook(
                  name: nameController.text,
                  description: descController.text.isEmpty ? null : descController.text,
                  currency: currencyController.text,
                );
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(isEditing ? 'Save' : 'Create'),
          ),
        ],
      ),
    );
  }
}
