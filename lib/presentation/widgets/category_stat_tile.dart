import 'package:flutter/material.dart';
import '../../utils/constants/app_constants.dart';
import '../../utils/extensions/currency_utils.dart';
import '../providers/providers.dart';

class CategoryStatTile extends StatelessWidget {
  final CategoryStats stat;
  final String currencySymbol;
  final bool isIncome;

  const CategoryStatTile({
    super.key,
    required this.stat,
    required this.currencySymbol,
    required this.isIncome,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(stat.category.color);

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingS),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                stat.category.iconCode,
                style: const TextStyle(fontSize: 22),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stat.category.name,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: stat.percentage / 100,
                    minHeight: 6,
                    backgroundColor: AppColors.divider,
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyUtils.format(stat.amount, symbol: currencySymbol),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                '${stat.percentage.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
