import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';
import '../../../../widgets/errors/error_view.dart';
import '../../../../widgets/loading/shimmer_loading.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../subscription/data/subscription_repository.dart';
import '../../../subscription/presentation/widgets/premium_upsell_card.dart';
import '../providers/gold_price_provider.dart';
import '../../data/announcement_repository.dart';
import '../widgets/announcement_tile.dart';
import '../widgets/live_price_card.dart';
import '../widgets/market_summary_row.dart';
import '../widgets/price_chart_widget.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pricesAsync = ref.watch(goldPricesStreamProvider);
    final announcementsAsync = ref.watch(announcementsStreamProvider);
    final isPremium = ref.watch(isPremiumProvider);
    final profile = ref.watch(authStateProvider).profile;
    final selected = ref.watch(selectedGoldPriceProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.goldPrimary,
          onRefresh: () async {
            ref.invalidate(goldPricesStreamProvider);
            ref.invalidate(announcementsStreamProvider);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppConstants.appName,
                            style: AppTypography.textTheme.headlineMedium,
                          ),
                          Text(
                            'Hello, ${profile?.displayName ?? 'Trader'}',
                            style: AppTypography.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.surfaceBorder),
                        ),
                        child: const Icon(
                          Icons.notifications_outlined,
                          color: AppColors.goldPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    pricesAsync.when(
                      data: (prices) {
                        if (prices.isEmpty) {
                          return const EmptyStateView(
                            title: 'No prices available',
                            subtitle: 'Check back soon for live gold rates.',
                            icon: Icons.monetization_on_outlined,
                          );
                        }
                        final featured = selected ?? prices.first;
                        final historyAsync = ref.watch(
                          goldPriceHistoryProvider(featured.id),
                        );

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            historyAsync.maybeWhen(
                              data: (h) {
                                double? trend;
                                if (h.length >= 2) {
                                  final last = h.last.midPrice;
                                  final prev = h[h.length - 2].midPrice;
                                  if (prev > 0) {
                                    trend = ((last - prev) / prev) * 100;
                                  }
                                }
                                return LivePriceCard(
                                  price: featured,
                                  trendPercent: trend,
                                );
                              },
                              orElse: () => LivePriceCard(price: featured),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Market summary',
                              style: AppTypography.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 12),
                            MarketSummaryRow(prices: prices),
                            const SizedBox(height: 24),
                            historyAsync.when(
                              data: (history) => PriceChartWidget(
                                history: history,
                                currency: featured.currency,
                              ),
                              loading: () => const PriceCardSkeleton(),
                              error: (e, _) => ErrorView(message: '$e'),
                            ),
                          ],
                        );
                      },
                      loading: () => const PriceCardSkeleton(),
                      error: (e, _) => ErrorView(
                        message: '$e',
                        onRetry: () => ref.invalidate(goldPricesStreamProvider),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (!isPremium) ...[
                      const PremiumUpsellCard(),
                      const SizedBox(height: 24),
                    ],
                    Text(
                      'Announcements',
                      style: AppTypography.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    announcementsAsync.when(
                      data: (items) {
                        if (items.isEmpty) {
                          return const EmptyStateView(
                            title: 'No announcements',
                            icon: Icons.campaign_outlined,
                          );
                        }
                        return Column(
                          children: items
                              .map((a) => AnnouncementTile(announcement: a))
                              .toList(),
                        );
                      },
                      loading: () => const PriceCardSkeleton(),
                      error: (e, _) => ErrorView(message: '$e'),
                    ),
                    const SizedBox(height: 80),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
