import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/app_spacing.dart';

class CheckInCard extends StatelessWidget {
  final VoidCallback onCheckIn;

  const CheckInCard({
    super.key,
    required this.onCheckIn,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onCheckIn,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.spacing20),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        ),
        child: Column(
          children: [
            Text(
              'Check In Today',
              style: AppTypography.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.spacing8),
            Text(
              'Tap to log your progress',
              style: AppTypography.bodySmall,
            ),
            const SizedBox(height: AppSpacing.spacing16),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.spacing16,
                vertical: AppSpacing.spacing12,
              ),
              decoration: BoxDecoration(
                color: AppColors.textPrimary,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
              ),
              child: Text(
                'Check In',
                style: AppTypography.labelLarge.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 800.ms, duration: 400.ms).slideY(
          begin: 0.2,
          end: 0,
          delay: 800.ms,
          duration: 400.ms,
        );
  }
}