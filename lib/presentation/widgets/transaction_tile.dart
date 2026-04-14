import 'package:flutter/material.dart';
import '../../utils/constants/app_constants.dart';
import '../../utils/extensions/currency_utils.dart';
import '../../utils/extensions/date_utils.dart' as app_date;
import '../../data/models/transaction.dart';
import '../../data/models/category.dart';
import '../providers/providers.dart';

class TransactionTile extends StatelessWidget {
  final Transaction transaction;
  final Category category;
  final VoidCallback? onTap;
  final VoidCallback? onDismissed;

  const TransactionTile({
    super.key,
    required this.transaction,
    required this.category,
    this.onTap,
    this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = category.type.name == 'income';
    final color = isIncome ? AppColors.income : AppColors.expense;

    Widget tile = Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingM,
        vertical: AppDimensions.paddingXS,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingM,
          vertical: AppDimensions.paddingXS,
        ),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Color(category.color).withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              category.iconCode,
              style: const TextStyle(fontSize: 22),
            ),
          ),
        ),
        title: Text(
          category.name,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: transaction.note != null && transaction.note!.isNotEmpty
            ? Text(
                transaction.note!,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )
            : Text(
                app_date.DateUtils.formatTime(transaction.date),
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
        trailing: Text(
          '${isIncome ? '+' : '-'}${CurrencyUtils.format(transaction.amount)}',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: color,
            fontSize: 15,
          ),
        ),
        onTap: onTap,
      ),
    );

    if (onDismissed != null) {
      return Dismissible(
        key: Key(transaction.uuid),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          margin: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingM,
            vertical: AppDimensions.paddingXS,
          ),
          decoration: BoxDecoration(
            color: AppColors.expense,
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          ),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        confirmDismiss: (direction) => _confirmDelete(context),
        onDismissed: (direction) => onDismissed!(),
        child: tile,
      );
    }

    return tile;
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text('Are you sure you want to delete this transaction?'),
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
}
