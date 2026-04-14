import 'package:flutter/material.dart';
import '../../utils/constants/app_constants.dart';
import '../../utils/extensions/currency_utils.dart';

enum SummaryType { income, expense, balance }

class SummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final String currencySymbol;
  final SummaryType type;
  final bool isHighlighted;
  final IconData? icon;

  const SummaryCard({
    super.key,
    required this.title,
    required this.amount,
    required this.currencySymbol,
    this.type = SummaryType.balance,
    this.isHighlighted = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (type) {
      case SummaryType.income:
        color = AppColors.income;
        break;
      case SummaryType.expense:
        color = AppColors.expense;
        break;
      case SummaryType.balance:
        color = amount >= 0 ? AppColors.textPrimary : AppColors.expense;
        break;
    }

    return Card(
      color: isHighlighted ? AppColors.primary : null,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: color, size: 16),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  title,
                  style: TextStyle(
                    color: isHighlighted ? Colors.white70 : AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${type == SummaryType.income ? '+' : type == SummaryType.expense ? '-' : ''}${CurrencyUtils.format(amount.abs(), symbol: currencySymbol)}',
              style: TextStyle(
                fontSize: isHighlighted ? 28 : 20,
                fontWeight: FontWeight.bold,
                color: isHighlighted ? Colors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
