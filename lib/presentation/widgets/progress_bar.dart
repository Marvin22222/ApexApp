import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/streak.dart';

class ProgressBar extends StatelessWidget {
  final int currentXp;
  final int level;

  const ProgressBar({
    super.key,
    required this.currentXp,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    final currentLevelXp = xpForLevel(level);
    final nextLevelXp = xpForLevel(level + 1);
    final progress = currentXp - currentLevelXp;
    final totalNeeded = nextLevelXp - currentLevelXp;
    final percentage = (progress / totalNeeded).clamp(0.0, 1.0);

    return Column(
      children: [
        // Level indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Level $level',
              style: AppTypography.labelLarge,
            ),
            const SizedBox(width: 8),
            Text(
              levelTitle(level),
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.accentFire,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.spacing8),

        // Progress bar
        Container(
          height: 6,
          decoration: BoxDecoration(
            color: AppColors.progressTrack,
            borderRadius: BorderRadius.circular(3),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    width: constraints.maxWidth * percentage,
                    decoration: BoxDecoration(
                      color: AppColors.progressFill,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.spacing8),

        // XP text
        Text(
          '$progress / $totalNeeded XP',
          style: AppTypography.bodySmall,
        ),
      ],
    );
  }
}