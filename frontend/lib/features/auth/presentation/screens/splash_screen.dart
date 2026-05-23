import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A1608), AppColors.background],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                AppConstants.appName,
                style: AppTypography.textTheme.displayLarge?.copyWith(
                  color: AppColors.goldPrimary,
                ),
              ),
              const SizedBox(height: 24),
              const CircularProgressIndicator(color: AppColors.goldPrimary),
              const SizedBox(height: 16),
              Text(
                'Connecting to Supabase…',
                style: AppTypography.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
