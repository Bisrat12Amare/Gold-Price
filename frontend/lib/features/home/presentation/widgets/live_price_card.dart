import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../models/gold_price_model.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';
import '../../../../widgets/cards/premium_card.dart';

class LivePriceCard extends StatelessWidget {
  const LivePriceCard({
    super.key,
    required this.price,
    this.trendPercent,
  });

  final GoldPriceModel price;
  final double? trendPercent;

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      glow: true,
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.goldPrimary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'LIVE • ${karatLabel(price.karat)} ${unitLabel(price.unit)}',
                  style: AppTypography.textTheme.labelSmall?.copyWith(
                    color: AppColors.goldPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (trendPercent != null) TrendBadge(changePercent: trendPercent!),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Sell price',
            style: AppTypography.textTheme.labelSmall,
          ),
          const SizedBox(height: 4),
          ShaderMask(
            shaderCallback: (bounds) =>
                AppColors.goldGradient.createShader(bounds),
            child: Text(
              formatPrice(price.sellPrice, currency: price.currency),
              style: AppTypography.textTheme.displayLarge?.copyWith(
                color: Colors.white,
                fontSize: 40,
              ),
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(
                duration: 2400.ms,
                color: AppColors.goldAccent.withValues(alpha: 0.3),
              ),
          const SizedBox(height: 20),
          Row(
            children: [
              _PriceChip(
                label: 'Buy',
                value: formatPrice(price.buyPrice, currency: price.currency),
              ),
              const SizedBox(width: 12),
              _PriceChip(
                label: 'Spread',
                value: formatPercent(price.spreadPercent),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Updated ${formatDateTime(price.updatedAt)}',
            style: AppTypography.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _PriceChip extends StatelessWidget {
  const _PriceChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.textTheme.labelSmall),
            const SizedBox(height: 4),
            Text(value, style: AppTypography.textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}
