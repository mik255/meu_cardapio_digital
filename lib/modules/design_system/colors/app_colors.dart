import 'package:flutter/material.dart';

/// Core color palette abstraction for theming per restaurant
class AppColors {
  final Color primary;
  final Color primaryLight;
  final Color secondary;
  final Color background;
  final Color surface;
  final Color text;
  final Color textSecondary;
  final Color success;
  final Color error;
  final Color divider;
  final Color cardBackground;

  const AppColors({
    required this.primary,
    required this.primaryLight,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.text,
    required this.textSecondary,
    required this.success,
    required this.error,
    required this.divider,
    required this.cardBackground,
  });

  /// Default theme based on the design (Pink/Red accent)
  factory AppColors.defaultTheme() {
    return const AppColors(
      primary: Color(0xFFE94057),
      primaryLight: Color(0xFFFFF0F2),
      secondary: Color(0xFF2D2D2D),
      background: Color(0xFFF8F9FA),
      surface: Color(0xFFFFFFFF),
      text: Color(0xFF1A1A1A),
      textSecondary: Color(0xFF6B7280),
      success: Color(0xFF22C55E),
      error: Color(0xFFEF4444),
      divider: Color(0xFFEEEEEE),
      cardBackground: Color(0xFFFFFFFF),
    );
  }

  /// Dark theme variant
  factory AppColors.darkTheme() {
    return const AppColors(
      primary: Color(0xFFE94057),
      primaryLight: Color(0xFF3D2A30),
      secondary: Color(0xFFE5E7EB),
      background: Color(0xFF0F0F0F),
      surface: Color(0xFF1A1A1A),
      text: Color(0xFFF9FAFB),
      textSecondary: Color(0xFF9CA3AF),
      success: Color(0xFF22C55E),
      error: Color(0xFFEF4444),
      divider: Color(0xFF2D2D2D),
      cardBackground: Color(0xFF1F1F1F),
    );
  }
}
