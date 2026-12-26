import 'package:flutter/material.dart';

/// Official Rupee365 brand color palette and semantic tokens.
abstract final class AppColors {
  // Brand palette
  static const Color forestGreen = Color(0xFF063B2C);
  static const Color emeraldGreen = Color(0xFF16A765);
  static const Color limeGreen = Color(0xFF9BEA35);
  static const Color gold = Color(0xFFF5C542);
  static const Color warmIvory = Color(0xFFFFF8E8);

  // Light neutrals
  static const Color backgroundLight = Color(0xFFF5F7F4);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceMutedLight = Color(0xFFECF1EC);
  static const Color borderLight = Color(0xFFDCE4DD);
  static const Color textPrimaryLight = Color(0xFF1C2923);
  static const Color textSecondaryLight = Color(0xFF758078);

  // Dark neutrals
  static const Color backgroundDark = Color(0xFF0D1713);
  static const Color surfaceDark = Color(0xFF15231D);
  static const Color surfaceMutedDark = Color(0xFF1E3028);
  static const Color borderDark = Color(0xFF283E34);
  static const Color textPrimaryDark = Color(0xFFF0F5F2);
  static const Color textSecondaryDark = Color(0xFF9BA8A0);

  // Semantic colors
  static const Color success = Color(0xFF16A765);
  static const Color warning = Color(0xFFD99B16);
  static const Color error = Color(0xFFC93B3B);
  static const Color errorLight = Color(0xFFFDECEC);
  static const Color errorDark = Color(0xFF3A1D1D);
  static const Color info = Color(0xFF2B6CB0);
}
