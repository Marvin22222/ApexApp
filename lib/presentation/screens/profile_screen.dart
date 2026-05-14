import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/streak.dart';
import '../../data/services/database_service.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FutureBuilder(
          future: DatabaseService.instance.getStreak(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final streak = snapshot.data as Streak;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.horizontalPadding),
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.spacing48),

                  // Avatar
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.cardBackground,
                    ),
                    child: Center(
                      child: Text(
                        'A',
                        style: AppTypography.displaySmall.copyWith(
                          color: AppColors.accentFire,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing16),

                  // Level
                  Text(
                    'Level ${streak.level}',
                    style: AppTypography.headlineMedium,
                  ),
                  Text(
                    levelTitle(streak.level),
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.accentFire,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.spacing48),

                  // Stats
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.spacing20),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
                    ),
                    child: Column(
                      children: [
                        _buildStatRow('Current Streak', '${streak.currentStreak} days'),
                        const Divider(height: 24),
                        _buildStatRow('Longest Streak', '${streak.longestStreak} days'),
                        const Divider(height: 24),
                        _buildStatRow('Total Clean Days', '${streak.longestStreak}'),
                        const Divider(height: 24),
                        _buildStatRow('Total XP', '${streak.totalXp}'),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.spacing24),

                  // Settings items
                  _buildSettingsItem(
                    icon: Icons.download_outlined,
                    title: 'Export Data',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Export coming soon')),
                      );
                    },
                  ),
                  _buildSettingsItem(
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    onTap: () {},
                  ),
                  _buildSettingsItem(
                    icon: Icons.info_outline,
                    title: 'About',
                    onTap: () {},
                  ),

                  const SizedBox(height: AppSpacing.spacing32),

                  Text(
                    'Version 1.0.0',
                    style: AppTypography.bodySmall,
                  ),

                  const SizedBox(height: AppSpacing.spacing48),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodyMedium),
        Text(value, style: AppTypography.labelLarge),
      ],
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.spacing16),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.divider),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.textSecondary),
            const SizedBox(width: AppSpacing.spacing16),
            Expanded(
              child: Text(title, style: AppTypography.bodyLarge),
            ),
            const Icon(
              Icons.chevron_right,
              size: 22,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}