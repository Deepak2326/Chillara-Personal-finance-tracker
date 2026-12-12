// app_colors.dart — Chillara's complete color palette.
//
// All colors used in the app are defined here.
// NEVER hardcode a color like Color(0xFF...) anywhere else in the app.
// Always use AppColors.something — this makes it easy to change the
// design later without hunting through hundreds of files.

import 'package:flutter/material.dart';

class AppColors {
  AppColors._(); // Private constructor — this class is never instantiated

  // ─── Brand Colors ──────────────────────────────────────────────────────────
  // The primary green communicates growth, savings, and money.

  static const Color primary = Color(0xFF00C896);       // Main teal-green
  static const Color primaryDark = Color(0xFF00A87E);   // Darker shade for pressed states
  static const Color primaryLight = Color(0xFFB2F0E0);  // Light tint for backgrounds

  // ─── Semantic Colors ───────────────────────────────────────────────────────
  // These colors carry meaning — use them consistently.

  static const Color income = Color(0xFF00C896);        // Green — money coming in
  static const Color expense = Color(0xFFFF5252);       // Red — money going out
  static const Color refund = Color(0xFF448AFF);        // Blue — money returned
  static const Color transfer = Color(0xFFFFAB40);      // Orange — internal move

  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // ─── Neutral / Grey Scale ──────────────────────────────────────────────────

  static const Color grey50 = Color(0xFFFAFAFA);
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey200 = Color(0xFFEEEEEE);
  static const Color grey300 = Color(0xFFE0E0E0);
  static const Color grey400 = Color(0xFFBDBDBD);
  static const Color grey500 = Color(0xFF9E9E9E);
  static const Color grey600 = Color(0xFF757575);
  static const Color grey700 = Color(0xFF616161);
  static const Color grey800 = Color(0xFF424242);
  static const Color grey900 = Color(0xFF212121);

  // ─── Light Theme Surfaces ──────────────────────────────────────────────────

  static const Color lightBackground = Color(0xFFF8F9FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF1F3F4);
  static const Color lightOnSurface = Color(0xFF1A1A2E);
  static const Color lightOnSurfaceVariant = Color(0xFF757575);

  // ─── Dark Theme Surfaces ───────────────────────────────────────────────────

  static const Color darkBackground = Color(0xFF0F0F1A);
  static const Color darkSurface = Color(0xFF1A1A2E);
  static const Color darkSurfaceVariant = Color(0xFF252540);
  static const Color darkOnSurface = Color(0xFFF8F9FA);
  static const Color darkOnSurfaceVariant = Color(0xFFBDBDBD);

  // ─── Category Colors ───────────────────────────────────────────────────────
  // Each spending category has its own color for charts and icons.

  static const Color categoryFood = Color(0xFFFF7043);
  static const Color categoryTransport = Color(0xFF42A5F5);
  static const Color categoryShoping = Color(0xFFAB47BC);
  static const Color categoryHealth = Color(0xFF26A69A);
  static const Color categoryEntertainment = Color(0xFFFFCA28);
  static const Color categoryBills = Color(0xFF78909C);
  static const Color categoryEducation = Color(0xFF5C6BC0);
  static const Color categoryOther = Color(0xFF8D6E63);
}
