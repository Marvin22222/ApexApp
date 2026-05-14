import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/services/database_service.dart';

final achievementsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return await DatabaseService.instance.getAchievements();
});

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final achievementsAsync = ref.watch(achievementsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(AppSpacing.horizontalPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Achievements', style: AppTypography.headlineLarge),
                  achievementsAsync.when(
                    data: (achievements) => Text(
                      '${achievements.length}/24',
                      style: AppTypography.bodyMedium,
                    ),
                    loading: () => const SizedBox(),
                    error: (_, __) => const SizedBox(),
                  ),
                ],
              ),
            ),

            // Achievements grid
            Expanded(
              child: achievementsAsync.when(
                data: (achievements) => _buildAchievementsGrid(achievements),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, s) => Center(child: Text('Error: $e')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementsGrid(List<Map<String, dynamic>> earned) {
    final earnedIds = earned.map((a) => a['badge_id'] as String).toSet();

    final allBadges = [
      {'id': 'welcome', 'name': 'Welcome', 'desc': 'Started your journey'},
      {'id': 'first_day', 'name': 'First Step', 'desc': '1 day streak'},
      {'id': 'week', 'name': 'Week Warrior', 'desc': '7 day streak'},
      {'id': 'month', 'name': 'Iron Will', 'desc': '30 day streak'},
      {'id': 'century', 'name': 'Century Club', 'desc': '100 day streak'},
      {'id': 'year', 'name': 'Year Master', 'desc': '365 day streak'},
      {'id': 'phoenix', 'name': 'Phoenix', 'desc': 'Relapse and comeback'},
      {'id': 'consistent', 'name': 'Consistent', 'desc': '30 days logged'},
      {'id': 'xp_100', 'name': 'Rising Star', 'desc': '100 XP earned'},
      {'id': 'xp_500', 'name': 'High Flyer', 'desc': '500 XP earned'},
      {'id': 'xp_1000', 'name': 'Sky Breaker', 'desc': '1000 XP earned'},
      {'id': 'checkin_7', 'name': 'Dedicated', 'desc': '7 check-ins'},
    ];

    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.horizontalPadding),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: AppSpacing.spacing16,
        crossAxisSpacing: AppSpacing.spacing16,
        childAspectRatio: 0.85,
      ),
      itemCount: allBadges.length,
      itemBuilder: (context, index) {
        final badge = allBadges[index];
        final isEarned = earnedIds.contains(badge['id']);

        return _buildBadgeCard(
          name: badge['name'] as String,
          desc: badge['desc'] as String,
          isEarned: isEarned,
        );
      },
    );
  }

  Widget _buildBadgeCard({
    required String name,
    required String desc,
    required bool isEarned,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.spacing16),
      decoration: BoxDecoration(
        color: isEarned ? AppColors.cardBackground : AppColors.background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        border: Border.all(
          color: isEarned ? AppColors.divider : AppColors.divider.withOpacity(0.5),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isEarned ? AppColors.accentFire.withOpacity(0.1) : AppColors.backgroundSecondary,
            ),
            child: Icon(
              isEarned ? Icons.emoji_events : Icons.lock_outline,
              color: isEarned ? AppColors.accentFire : AppColors.textTertiary,
              size: 24,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing8),
          Text(
            name,
            style: AppTypography.labelMedium.copyWith(
              color: isEarned ? AppColors.textPrimary : AppColors.textTertiary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            desc,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textTertiary,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}