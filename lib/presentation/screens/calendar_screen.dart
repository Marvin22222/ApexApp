import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/services/database_service.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(AppSpacing.horizontalPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => _changeMonth(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text(
                    DateFormat('MMMM yyyy').format(_currentMonth),
                    style: AppTypography.headlineMedium,
                  ),
                  IconButton(
                    onPressed: () => _changeMonth(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),

            // Weekday headers
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.horizontalPadding,
              ),
              child: Row(
                children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                    .map((day) => Expanded(
                          child: Center(
                            child: Text(
                              day,
                              style: AppTypography.labelMedium,
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.spacing16),

            // Calendar grid
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: DatabaseService.instance.getMonthData(
                  _currentMonth.year,
                  _currentMonth.month,
                ),
                builder: (context, snapshot) {
                  return _buildCalendarGrid(snapshot.data ?? []);
                },
              ),
            ),

            // Stats
            _buildStats(),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarGrid(List<Map<String, dynamic>> monthData) {
    final firstDayOfMonth = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final lastDayOfMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 0);
    final firstWeekday = firstDayOfMonth.weekday;

    final daysInMonth = lastDayOfMonth.day;
    final today = DateTime.now();

    // Create map of dates with data
    final Map<String, bool> dataMap = {};
    for (var data in monthData) {
      final date = data['date'].toString().split('T')[0];
      dataMap[date] = true;
    }

    // Calculate total weeks
    final startOffset = firstWeekday == 1 ? 0 : firstWeekday - 1;
    final totalCells = ((startOffset + daysInMonth) / 7).ceil() * 7;

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.horizontalPadding),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1,
      ),
      itemCount: totalCells,
      itemBuilder: (context, index) {
        final dayNumber = index - startOffset + 1;

        if (dayNumber < 1 || dayNumber > daysInMonth) {
          return const SizedBox();
        }

        final date = DateTime(_currentMonth.year, _currentMonth.month, dayNumber);
        final dateString = DateFormat('yyyy-MM-dd').format(date);
        final hasData = dataMap.containsKey(dateString);
        final isToday = date.year == today.year &&
            date.month == today.month &&
            date.day == today.day;

        return Center(
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: hasData ? AppColors.streakClean : Colors.transparent,
              border: isToday
                  ? Border.all(color: AppColors.accentFire, width: 2)
                  : null,
            ),
            child: Center(
              child: Text(
                '$dayNumber',
                style: AppTypography.bodyMedium.copyWith(
                  color: hasData ? Colors.white : AppColors.textSecondary,
                  fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStats() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.spacing24),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.divider),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('This Month', '12', 'days'),
          Container(width: 1, height: 30, color: AppColors.divider),
          _buildStatItem('Longest Streak', '8', 'days'),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, String unit) {
    return Column(
      children: [
        Text(label, style: AppTypography.bodySmall),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(value, style: AppTypography.headlineMedium),
            const SizedBox(width: 4),
            Text(unit, style: AppTypography.bodySmall),
          ],
        ),
      ],
    );
  }

  void _changeMonth(int delta) {
    setState(() {
      _currentMonth = DateTime(
        _currentMonth.year,
        _currentMonth.month + delta,
        1,
      );
    });
  }
}