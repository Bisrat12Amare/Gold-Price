import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';
import '../../../../widgets/cards/premium_card.dart';
import '../../data/subscription_repository.dart';

class PremiumScreen extends ConsumerWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subAsync = ref.watch(subscriptionStreamProvider);
    final isPremium = ref.watch(isPremiumProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Premium')),
      body: subAsync.when(
        data: (sub) {
          final plan = sub?.planType ?? 'free';
          final status = sub?.status ?? 'active';

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              PremiumCard(
                glow: isPremium,
                child: Column(
                  children: [
                    if (isPremium) const PremiumBadge(),
                    const SizedBox(height: 16),
                    Text(
                      isPremium ? 'You are Premium' : 'Free plan',
                      style: AppTypography.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Status: $status • Plan: $plan',
                      style: AppTypography.textTheme.bodyMedium,
                    ),
                    if (sub?.trialEndsAt != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Trial ends: ${sub!.trialEndsAt!.toLocal()}',
                        style: AppTypography.textTheme.labelSmall,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _PlanCard(
                title: 'Free',
                price: '0 ETB',
                features: const [
                  'Live gold prices',
                  'Basic announcements',
                  'Limited history',
                ],
                isActive: plan == 'free',
                isLocked: false,
              ),
              const SizedBox(height: 16),
              _PlanCard(
                title: 'Premium',
                price: '299 ETB / mo',
                features: const [
                  'Unlimited price alerts',
                  'Full price history & charts',
                  'Priority announcements',
                  'Export data',
                ],
                isActive: plan == 'premium' || plan == 'enterprise',
                isLocked: !isPremium,
                highlighted: true,
              ),
              const SizedBox(height: 16),
              _PlanCard(
                title: 'Enterprise',
                price: 'Contact us',
                features: const [
                  'API access',
                  'Multi-user admin',
                  'Custom integrations',
                ],
                isActive: plan == 'enterprise',
                isLocked: plan != 'enterprise',
              ),
              const SizedBox(height: 24),
              Text(
                'Upgrade is managed by your administrator or payment provider integration.',
                style: AppTypography.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.goldPrimary),
        ),
        error: (e, _) => Center(child: Text('$e')),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.price,
    required this.features,
    required this.isActive,
    required this.isLocked,
    this.highlighted = false,
  });

  final String title;
  final String price;
  final List<String> features;
  final bool isActive;
  final bool isLocked;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      glow: highlighted,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTypography.textTheme.titleLarge),
              if (isActive)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'ACTIVE',
                    style: AppTypography.textTheme.labelSmall?.copyWith(
                      color: AppColors.success,
                    ),
                  ),
                ),
              if (isLocked && !isActive)
                const Icon(Icons.lock, color: AppColors.textMuted, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(price, style: AppTypography.textTheme.headlineMedium?.copyWith(
            color: AppColors.goldPrimary,
          )),
          const SizedBox(height: 12),
          ...features.map(
            (f) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Icon(
                    isLocked && !isActive
                        ? Icons.lock_outline
                        : Icons.check_circle_outline,
                    size: 18,
                    color: isLocked && !isActive
                        ? AppColors.textMuted
                        : AppColors.goldPrimary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(f, style: AppTypography.textTheme.bodyMedium),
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
