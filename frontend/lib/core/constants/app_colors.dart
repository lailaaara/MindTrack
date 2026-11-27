import 'package:flutter/material.dart';

class AppColors {
  static bool isDark = true;

  // Theme Backgrounds
  static Color get background => isDark ? const Color(0xFF0B1512) : const Color(0xFFF4F8F6);
  static Color get backgroundDark => isDark ? const Color(0xFF08100E) : const Color(0xFFE6EFEA);
  static Color get backgroundLight => isDark ? const Color(0xFF10241E) : const Color(0xFFFFFFFF);

  // Surface & Cards
  static Color get surface => isDark ? const Color(0xFF142520) : const Color(0xFFFFFFFF);
  static Color get surfaceLight => isDark ? const Color(0xFF1A312B) : const Color(0xFFEEF5F1);
  static Color get surfaceVariant => isDark ? const Color(0xFF1D362F) : const Color(0xFFE2EDE7);
  static Color get border => isDark ? const Color(0xFF1E3A30) : const Color(0xFFD6E4DC);
  static Color get divider => isDark ? const Color(0xFF1A332A) : const Color(0xFFDFEAE3);

  // Primary Accent (Vibrant Coral Orange)
  static const Color accentCoral = Color(0xFFFF6B35);
  static const Color accentCoralLight = Color(0xFFFF8557);
  static const Color accentCoralDark = Color(0xFFE5531D);

  // Auxiliary Accent (Golden Amber & Emerald Mint)
  static const Color accentGolden = Color(0xFFFBBF24);
  static const Color accentMint = Color(0xFF2DD4BF);
  static Color get accentMintText => isDark ? accentMint : const Color(0xFF0D9488);
  static const Color accentEmerald = Color(0xFF10B981);

  // Legacy mappings for consistency
  static Color get primary => surface;
  static Color get primaryLight => surfaceLight;
  static Color get primaryDark => background;
  static const Color accent = accentCoral;
  static const Color accentLight = accentCoralLight;
  static const Color accentDark = accentCoralDark;

  // Typography
  static Color get textPrimary => isDark ? const Color(0xFFFFFFFF) : const Color(0xFF0F241D);
  static Color get textSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF50685D);
  static Color get textMuted => isDark ? const Color(0xFF64748B) : const Color(0xFF7E968B);

  // Feedback Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF38BDF8);
}
