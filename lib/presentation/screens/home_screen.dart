import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/streak.dart';
import '../../data/services/database_service.dart';
import '../widgets/streak_hero.dart';
import '../widgets/progress_bar.dart';
import '../widgets/check_in_card.dart';

final streakProvider = FutureProvider<Streak>((ref) async {
  return await DatabaseService.instance.getStreak();
});

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final streakAsync = ref.watch(streakProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: streakAsync.when(
          data: (streak) => _buildContent(streak),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, s) => Center(child: Text('Error: $e')),
        ),
      ),
    );
  }

  Widget _buildContent(Streak streak) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.horizontalPadding,
        vertical: AppSpacing.verticalPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: AppSpacing.spacing48),
          
          // Streak Hero
          StreakHero(
            currentStreak: streak.currentStreak,
            longestStreak: streak.longestStreak,
          ),

          const SizedBox(height: AppSpacing.spacing48),

          // Level Progress
          ProgressBar(
            currentXp: streak.totalXp,
            level: streak.level,
          ),

          const SizedBox(height: AppSpacing.spacing48),

          // Check-In Card
          CheckInCard(
            onCheckIn: () => _handleCheckIn(streak),
          ),

          const SizedBox(height: AppSpacing.spacing32),

          // Motivational Quote
          _buildMotivationalQuote(),

          const SizedBox(height: AppSpacing.spacing64),
        ],
      ),
    );
  }

  Widget _buildMotivationalQuote() {
    final quotes = [
      'Every day is a new opportunity to grow stronger.',
      'Progress, not perfection.',
      'You are not your lowest moment.',
      'Small steps lead to big changes.',
      'The journey of a thousand miles begins with a single step.',
    ];
    final quote = quotes[DateTime.now().day % quotes.length];

    return Text(
      '"$quote"',
      style: AppTypography.bodyMedium.copyWith(
        fontStyle: FontStyle.italic,
      ),
      textAlign: TextAlign.center,
    ).animate().fadeIn(duration: 500.ms);
  }

  Future<void> _handleCheckIn(Streak streak) async {
    HapticFeedback.mediumImpact();

    // Show mood selection
    final mood = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CheckInBottomSheet(),
    );

    if (mood != null && mounted) {
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      
      // Save check-in
      await DatabaseService.instance.saveCheckIn(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        date: today,
        mood: mood,
        energy: 3,
        stress: 3,
      );

      // Update streak
      final newStreak = streak.copyWith(
        currentStreak: streak.currentStreak + 1,
        longestStreak: streak.currentStreak + 1 > streak.longestStreak
            ? streak.currentStreak + 1
            : streak.longestStreak,
        lastCheckIn: DateTime.now(),
      );
      await DatabaseService.instance.updateStreak(newStreak);

      // Award XP
      await DatabaseService.instance.awardXp(50);

      // Refresh
      ref.invalidate(streakProvider);

      if (mounted) {
        HapticFeedback.heavyImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '+50 XP! Keep going!',
              style: AppTypography.labelLarge.copyWith(color: Colors.white),
            ),
            backgroundColor: AppColors.accentFire,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
            ),
          ),
        );
      }
    }
  }
}

class CheckInBottomSheet extends StatefulWidget {
  const CheckInBottomSheet({super.key});

  @override
  State<CheckInBottomSheet> createState() => _CheckInBottomSheetState();
}

class _CheckInBottomSheetState extends State<CheckInBottomSheet> {
  int _selectedMood = 3;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXLarge),
        ),
      ),
      padding: const EdgeInsets.all(AppSpacing.spacing24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 36,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2.5),
            ),
          ),
          const SizedBox(height: AppSpacing.spacing32),

          // Title
          Text(
            'How are you feeling today?',
            style: AppTypography.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.spacing32),

          // Mood Selector
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final mood = index + 1;
              final isSelected = _selectedMood == mood;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedMood = mood);
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? AppColors.accentFire
                              : AppColors.backgroundSecondary,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.accentFire
                                : AppColors.divider,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '$mood',
                            style: AppTypography.headlineMedium.copyWith(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.spacing32),

          // Check-In Button
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.pop(context, _selectedMood),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                ),
              ),
              child: Text(
                'Check In',
                style: AppTypography.labelLarge.copyWith(color: Colors.white),
              ),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
    );
  }
}