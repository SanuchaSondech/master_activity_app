import 'package:flutter/material.dart';

abstract class AppColors {
  // Background & Surfaces
  static const Color bgLight = Color(0xFFFFFDF7);
  static const Color bgDark = Color(0xFF1E1B18);
  static const Color surfaceLight = Color(0xFFFAF6EE);
  static const Color surfaceDark = Color(0xFF2A2622);

  // Brand Accents
  static const Color primary = Color(0xFFE07A5F);
  static const Color secondary = Color(0xFF81B29A);
  static const Color textPrimary = Color(0xFF3D405B);
  static const Color textSecondary = Color(0xFF8D99AE);

  // Post-it Note Theme Colors & Corresponding Text Colors
  static const Color postitYellow = Color(0xFFFFF3B0);
  static const Color postitYellowText = Color(0xFF4A3E00);

  static const Color postitPink = Color(0xFFFFD6BA);
  static const Color postitPinkText = Color(0xFF592500);

  static const Color postitGreen = Color(0xFFD8E2DC);
  static const Color postitGreenText = Color(0xFF1B4332);

  static const Color postitBlue = Color(0xFFBEE1E6);
  static const Color postitBlueText = Color(0xFF1D3557);

  static const Color postitPurple = Color(0xFFE0C3FC);
  static const Color postitPurpleText = Color(0xFF4A126B);

  // Semantic Status
  static const Color success = Color(0xFF81B29A);
  static const Color warning = Color(0xFFF2CC8F);
  static const Color error = Color(0xFFE63946);
}
