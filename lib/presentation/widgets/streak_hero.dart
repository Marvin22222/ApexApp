import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/streak.dart';

class StreakHero extends StatelessWidget {
  final int currentStreak;
  final int longestStreak;

  const StreakHero({
    super.key,
    required this.currentStreak,
    required this.longestStreak,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Main streak number
        Text(
          '$currentStreak',
          style: AppTypography.displayLarge.copyWith(
            fontSize: 96,
            fontWeight: FontWeight.w800,
          ),
        )
            .animate()
            .fadeIn(duration: 400.ms)
            .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1)),

        // "days" label
        Text(
          currentStreak == 1 ? 'day' : 'days',
          style: AppTypography.headlineMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ).animate().fadeIn(delay: 200.ms, duration: 300.ms),

        const SizedBox(height: AppSpacing.spacing16),

        // Longest streak
        if (longestStreak > 0) ...[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing16,
              vertical: AppSpacing.spacing8,
            ),
            decoration: BoxDecoration(
              color: AppColors.backgroundSecondary,
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.local_fire_department_outlined,
                  size: 16,
                  color: AppColors.accentFire,
                ),
                const SizedBox(width: 4),
                Text(
                  'Longest: $longestStreak days',
                  style: AppTypography.labelMedium,
                ),
              ],
            ),
          ).animate().fadeIn(delay: 400.ms, duration: 300.ms),
        ],

        const SizedBox(height: AppSpacing.spacing24),

        // Streak status indicator
        _buildStreakStatus(),
      ],
    );
  }

  Widget _buildStreakStatus() {
    String status;
    IconData icon;
    Color color;

    if (currentStreak == 0) {
      status = 'Start today';
      icon = Icons.add_circle_outline;
      color = AppColors.textSecondary;
    } else if (currentStreak < 7) {
      status = 'Building momentum';
      icon = Icons.trending_up;
      color = AppColors.accentFire;
    } else if (currentStreak < 30) {
      status = 'On fire!';
      icon = Icons.local_fire_department;
      color = AppColors.accentFire;
    } else if (currentStreak < 100) {
      status = 'Unstoppable';
      icon = Icons.bolt;
      color = AppColors.accentFire;
    } else {
      status = 'Legendary';
      icon = Icons.star;
      color = AppColors.accentFire;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          status,
          style: AppTypography.labelMedium.copyWith(color: color),
        ),
      ],
    ).animate().fadeIn(delay: 600.ms, duration: 300.ms);
  }
}