import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';
import '../../../../widgets/buttons/werq_button.dart';
import '../../../../widgets/cards/premium_card.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../subscription/data/subscription_repository.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    final profile = auth.profile;
    final subAsync = ref.watch(subscriptionStreamProvider);
    final isPremium = ref.watch(isPremiumProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          PremiumCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.goldPrimary.withValues(alpha: 0.2),
                  child: Text(
                    (profile?.displayName ?? 'U')[0].toUpperCase(),
                    style: AppTypography.textTheme.headlineMedium?.copyWith(
                      color: AppColors.goldPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile?.displayName ?? 'User',
                        style: AppTypography.textTheme.titleLarge,
                      ),
                      Text(
                        profile?.email ?? '',
                        style: AppTypography.textTheme.bodyMedium,
                      ),
                      if (profile?.isAdmin == true) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Administrator',
                          style: AppTypography.textTheme.labelSmall?.copyWith(
                            color: AppColors.goldAccent,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (isPremium) const PremiumBadge(compact: true),
              ],
            ),
          ),
          const SizedBox(height: 20),
          subAsync.when(
            data: (sub) => PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Subscription', style: AppTypography.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  _InfoRow(
                    label: 'Plan',
                    value: sub?.planType ?? profile?.subscriptionStatus ?? 'free',
                  ),
                  _InfoRow(label: 'Status', value: sub?.status ?? '—'),
                  _InfoRow(
                    label: 'Currency',
                    value: profile?.preferredCurrency ?? 'ETB',
                  ),
                ],
              ),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('$e'),
          ),
          const SizedBox(height: 20),
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Account', style: AppTypography.textTheme.titleMedium),
                const SizedBox(height: 12),
                _InfoRow(label: 'Language', value: profile?.language ?? 'am'),
                _InfoRow(label: 'Phone', value: profile?.phone ?? '—'),
              ],
            ),
          ),
          const SizedBox(height: 32),
          WerqButton(
            label: 'Sign out',
            variant: WerqButtonVariant.outlined,
            icon: Icons.logout,
            onPressed: () async {
              await ref.read(authStateProvider.notifier).signOut();
            },
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.textTheme.bodyMedium),
          Text(value, style: AppTypography.textTheme.titleMedium),
        ],
      ),
    );
  }
}
