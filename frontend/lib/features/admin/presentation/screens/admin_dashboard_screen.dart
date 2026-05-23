import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../routes/route_names.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';
import '../../../../widgets/cards/premium_card.dart';
import '../../data/admin_repository.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(adminStatsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Admin dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Control center',
            style: AppTypography.textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Manage prices, announcements, and users',
            style: AppTypography.textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          statsAsync.when(
            data: (stats) => Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Users',
                    value: '${stats['users'] ?? 0}',
                    icon: Icons.people,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Prices',
                    value: '${stats['prices'] ?? 0}',
                    icon: Icons.monetization_on,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'News',
                    value: '${stats['announcements'] ?? 0}',
                    icon: Icons.campaign,
                  ),
                ),
              ],
            ),
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.goldPrimary),
            ),
            error: (e, _) => Text('$e'),
          ),
          const SizedBox(height: 24),
          _AdminMenuTile(
            title: 'Gold prices',
            subtitle: 'Update buy/sell rates',
            icon: Icons.price_change,
            onTap: () => context.push(RouteNames.adminPrices),
          ),
          _AdminMenuTile(
            title: 'Announcements',
            subtitle: 'Publish platform news',
            icon: Icons.edit_note,
            onTap: () => context.push(RouteNames.adminAnnouncements),
          ),
          _AdminMenuTile(
            title: 'Users',
            subtitle: 'Roles and account status',
            icon: Icons.manage_accounts,
            onTap: () => context.push(RouteNames.adminUsers),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(icon, color: AppColors.goldPrimary),
          const SizedBox(height: 8),
          Text(value, style: AppTypography.textTheme.headlineMedium),
          Text(label, style: AppTypography.textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _AdminMenuTile extends StatelessWidget {
  const _AdminMenuTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.goldPrimary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: AppColors.goldPrimary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTypography.textTheme.titleMedium),
                      Text(subtitle, style: AppTypography.textTheme.bodyMedium),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
