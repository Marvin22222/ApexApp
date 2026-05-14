import 'package:flutter/material.dart';

/// Apex App Colors - Clean Minimal Design
class AppColors {
  AppColors._();

  // Background (WHITE - cleanest possible)
  static const Color background = Color(0xFFFFFFFF);
  static const Color backgroundSecondary = Color(0xFFF5F5F7);

  // Text (Apple-style black)
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF86868B);
  static const Color textTertiary = Color(0xFFAEAEB2);

  // Accent: FIRE ORANGE (only where it matters)
  static const Color accentFire = Color(0xFFFF9500);
  static const Color accentFireLight = Color(0xFFFFD60A);

  // Streak Heatmap (grayscale with fire accent)
  static const Color streakClean = Color(0xFF000000);
  static const Color streakRelapse = Color(0xFFE5E5EA);
  static const Color streakToday = Color(0xFFFF9500);

  // Status Colors (minimal use)
  static const Color success = Color(0xFF34C759);
  static const Color error = Color(0xFFFF3B30);

  // Progress Bar
  static const Color progressTrack = Color(0xFFE5E5EA);
  static const Color progressFill = Color(0xFFFF9500);

  // Card
  static const Color cardBackground = Color(0xFFF5F5F7);

  // Divider
  static const Color divider = Color(0xFFE5E5EA);

  // Navigation
  static const Color navInactive = Color(0xFFAEAEB2);
  static const Color navActive = Color(0xFF000000);
}