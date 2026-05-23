import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../routes/route_names.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';
import '../../../../widgets/buttons/werq_button.dart';
import '../../../../widgets/cards/premium_card.dart';

class PremiumUpsellCard extends StatelessWidget {
  const PremiumUpsellCard({super.key});

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      glow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lock_outline, color: AppColors.goldPrimary),
              const SizedBox(width: 8),
              Text(
                'Unlock Premium',
                style: AppTypography.textTheme.titleLarge,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Unlimited price alerts, advanced charts, and priority announcements.',
            style: AppTypography.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          WerqButton(
            label: 'View plans',
            onPressed: () => context.go(RouteNames.premium),
            variant: WerqButtonVariant.outlined,
          ),
        ],
      ),
    );
  }
}

class LockedFeatureOverlay extends StatelessWidget {
  const LockedFeatureOverlay({
    super.key,
    required this.child,
    required this.isLocked,
  });

  final Widget child;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    if (!isLocked) return child;

    return Stack(
      children: [
        Opacity(opacity: 0.4, child: child),
        Positioned.fill(
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock, color: AppColors.goldPrimary, size: 32),
                const SizedBox(height: 8),
                Text(
                  'Premium feature',
                  style: AppTypography.textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
