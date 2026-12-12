import 'package:flutter/material.dart';

/// App-wide UI constants
class AppConstants {
  // Brand colors — fixed regardless of theme
  static const Color primaryColor = Color(0xFF6366F1);
  static const Color secondaryColor = Color(0xFF8B5CF6);
  static const Color accentColor = Color(0xFF10B981);
  static const Color errorColor = Color(0xFFEF4444);
  static const Color warningColor = Color(0xFFF59E0B);

  // Light-mode surface colors (used as fallback / in light theme)
  static const Color backgroundColor = Color(0xFFF9FAFB);
  static const Color surfaceColor = Colors.white;

  // Dark-mode surface colors
  static const Color darkBackgroundColor = Color(0xFF13131F);
  static const Color darkSurfaceColor = Color(0xFF1E1E2E);

  // Light-mode text colors
  static const Color textPrimaryColor = Color(0xFF111827);
  static const Color textSecondaryColor = Color(0xFF6B7280);
  static const Color textDisabledColor = Color(0xFF9CA3AF);

  // Dark-mode text colors
  static const Color darkTextPrimaryColor = Color(0xFFE2E8F0);
  static const Color darkTextSecondaryColor = Color(0xFF94A3B8);

  // Spacing
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;

  // Border radius
  static const double radiusS = 4.0;
  static const double radiusM = 8.0;
  static const double radiusL = 12.0;
  static const double radiusXL = 16.0;
  static const double radiusXXL = 24.0;

  // Font sizes
  static const double fontSizeXS = 12.0;
  static const double fontSizeS = 14.0;
  static const double fontSizeM = 16.0;
  static const double fontSizeL = 18.0;
  static const double fontSizeXL = 20.0;
  static const double fontSizeXXL = 24.0;
  static const double fontSizeXXXL = 32.0;

  // Icon sizes
  static const double iconSizeS = 16.0;
  static const double iconSizeM = 24.0;
  static const double iconSizeL = 32.0;
  static const double iconSizeXL = 48.0;

  // Animation durations
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);
}

/// Theme-aware color helpers — use these in widgets instead of
/// hardcoded AppConstants colors so dark mode works correctly.
extension AppColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get bg => isDark
      ? AppConstants.darkBackgroundColor
      : AppConstants.backgroundColor;

  Color get surface => isDark
      ? AppConstants.darkSurfaceColor
      : AppConstants.surfaceColor;

  Color get textPrimary => isDark
      ? AppConstants.darkTextPrimaryColor
      : AppConstants.textPrimaryColor;

  Color get textSecondary => isDark
      ? AppConstants.darkTextSecondaryColor
      : AppConstants.textSecondaryColor;

  Color get divider =>
      isDark ? const Color(0xFF2D2D3F) : const Color(0xFFE5E7EB);

  Color get cardShadow =>
      isDark ? Colors.black.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.06);
}
