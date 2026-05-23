import 'package:flutter/material.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../models/gold_price_model.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';

class MarketSummaryRow extends StatelessWidget {
  const MarketSummaryRow({super.key, required this.prices});

  final List<GoldPriceModel> prices;

  @override
  Widget build(BuildContext context) {
    final gramPrices = prices.where((p) => p.unit == 'gram').toList();

    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: gramPrices.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final p = gramPrices[i];
          return Container(
            width: 120,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.surfaceBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  karatLabel(p.karat),
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: AppColors.goldPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  formatCompact(p.sellPrice),
                  style: AppTypography.textTheme.titleMedium,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
