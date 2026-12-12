import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Skyline design system.
///
/// One cohesive deep-space base across the whole app, with a *meaningful*
/// accent per screen (sun = Now, azure = explore/Search, mint = health/Walk,
/// violet = the future/forecast, rose = caution/Air). Each screen wears its
/// accent as a soft "aurora" glow at the top rather than a clashing gradient,
/// so the app reads as one system.
class AppColors {
  AppColors._();

  // --- Base canvas ---
  static const Color bg0 = Color(0xFF070B18); // deepest (bottom)
  static const Color bg1 = Color(0xFF131A33); // top of the base gradient
  static const Color ink = Color(0xFF070B18); // dark used on bright accents

  // --- Text ---
  static const Color white = Color(0xFFF3F6FF); // primary text
  static const Color textMuted = Color(0xFF9AA4CC); // secondary/labels

  // --- Meaningful accents ---
  static const Color solar = Color(0xFFFFB454); // Now — the sun
  static const Color azure = Color(0xFF5AA9FF); // Search — explore
  static const Color mint = Color(0xFF34E3C0); // Walk — health/movement
  static const Color violet = Color(0xFF9D8CFF); // 7 days — the future
  static const Color rose = Color(0xFFFF8FA8); // Air & UV — caution

  // --- Back-compat aliases (older code referenced these names) ---
  static const Color sunAmber = solar;
  static const Color teal = mint;
  static const Color tealLight = Color(0xFF7FE9D4);
  static const Color coral = Color(0xFFFF6B6B);

  // --- Glass ---
  static Color get glassFill => white.withValues(alpha: 0.06);
  static Color get glassFillHigh => white.withValues(alpha: 0.10);
  static Color get glassBorder => white.withValues(alpha: 0.14);
}

/// The one base background gradient, shared by every screen.
const LinearGradient kBaseGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF131A33), Color(0xFF0C1124), Color(0xFF070B18)],
  stops: [0.0, 0.55, 1.0],
);

/// Per-screen accent used for the aurora glow and the bold element.
class AppAccents {
  AppAccents._();
  static const Color now = AppColors.solar;
  static const Color search = AppColors.azure;
  static const Color walk = AppColors.mint;
  static const Color week = AppColors.violet;
  static const Color air = AppColors.rose;
}

/// Kept for back-compat: screens still pass `AppGradients.x`, but they now all
/// resolve to the shared base gradient (the accent comes from the glow).
class AppGradients {
  AppGradients._();
  static const LinearGradient now = kBaseGradient;
  static const LinearGradient search = kBaseGradient;
  static const LinearGradient walk = kBaseGradient;
  static const LinearGradient week = kBaseGradient;
  static const LinearGradient air = kBaseGradient;
}

class AppSizes {
  AppSizes._();
  static const double radius = 24;
  static const double pad = 20;
  static const double gap = 16;
}

class AppText {
  AppText._();

  static TextStyle temp(double size) => GoogleFonts.outfit(
        fontSize: size,
        fontWeight: FontWeight.w200,
        color: AppColors.white,
        height: 1.0,
        letterSpacing: -1,
      );

  static TextStyle label(double size, {Color? color}) => GoogleFonts.outfit(
        fontSize: size,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.white,
        letterSpacing: -0.2,
      );

  static TextStyle body(double size, {Color? color}) => GoogleFonts.outfit(
        fontSize: size,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.white.withValues(alpha: 0.78),
      );

  static TextStyle small(double size) => GoogleFonts.outfit(
        fontSize: size,
        fontWeight: FontWeight.w500,
        color: AppColors.textMuted,
      );
}

ThemeData buildSkylineTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  final outfitFamily = GoogleFonts.outfit().fontFamily;
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg0,
    textTheme: base.textTheme.apply(fontFamily: outfitFamily),
    primaryTextTheme: base.primaryTextTheme.apply(fontFamily: outfitFamily),
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.solar,
      secondary: AppColors.mint,
      surface: AppColors.bg0,
    ),
  );
}
