import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../models/gold_price_history_model.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';
import '../../../../widgets/cards/premium_card.dart';

class PriceChartWidget extends StatelessWidget {
  const PriceChartWidget({
    super.key,
    required this.history,
    required this.currency,
  });

  final List<GoldPriceHistoryModel> history;
  final String currency;

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return const PremiumCard(
        child: SizedBox(
          height: 180,
          child: Center(child: Text('No history data yet')),
        ),
      );
    }

    final spots = history.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.midPrice);
    }).toList();

    final minY = history.map((h) => h.midPrice).reduce((a, b) => a < b ? a : b);
    final maxY = history.map((h) => h.midPrice).reduce((a, b) => a > b ? a : b);
    final padding = (maxY - minY) * 0.1 + 1;

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Price history', style: AppTypography.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Mid price ($currency)',
            style: AppTypography.textTheme.labelSmall,
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: AppColors.surfaceBorder,
                    strokeWidth: 1,
                  ),
                ),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: spots.length.toDouble() - 1,
                minY: minY - padding,
                maxY: maxY + padding,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: AppColors.goldPrimary,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.goldPrimary.withValues(alpha: 0.25),
                          AppColors.goldPrimary.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
