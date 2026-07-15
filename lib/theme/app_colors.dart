import 'package:flutter/material.dart';

/// Design tokens for the app.
///
/// Direction: an Apple-keynote-at-night feel — deep near-black stage,
/// frosted glass panels, and a single warm "trophy gold" accent reserved
/// for winners and CTAs, with a cool periwinkle used only for live/data
/// states. Two accents, one job each — not decoration.
class AppColors {
  AppColors._();

  // Stage
  static const background = Color(0xFF08090D);
  static const backgroundElevated = Color(0xFF121319);
  static const surface = Color(0xFF17181F);

  static const lightBackground = Color(0xFFF2F2F7);
  static const lightBackgroundElevated = Color(0xFFFFFFFF);
  static const lightSurface = Color(0xFFE5E5EA);

  // Glass
  static Color glassFill = Colors.white.withValues(alpha: 0.06);
  static Color glassFillStrong = Colors.white.withValues(alpha: 0.10);
  static Color glassBorder = Colors.white.withValues(alpha: 0.12);

  static Color lightGlassFill = Colors.black.withValues(alpha: 0.04);
  static Color lightGlassFillStrong = Colors.black.withValues(alpha: 0.08);
  static Color lightGlassBorder = Colors.black.withValues(alpha: 0.12);

  // Accents — used deliberately, not interchangeably
  static const gold = Color(0xFFE8B85C); // winners, CTAs, trophy moments
  static const goldSoft = Color(0xFFF3D9A4);
  static const periwinkle = Color(0xFF6C8EF5); // live data, in-progress states
  static const liveGreen = Color(0xFF4ADE80); // "voting is open" pulse

  // Text
  static const textPrimary = Color(0xFFF5F5F7);
  static const textSecondary = Color(0xFFA1A1A6);
  static const textTertiary = Color(0xFF6E6E73);

  static const lightTextPrimary = Color(0xFF1C1C1E);
  static const lightTextSecondary = Color(0xFF8E8E93);
  static const lightTextTertiary = Color(0xFFAEAEB2);

  // Podium ranks (dashboard signature element)
  static const rank1 = gold;
  static const rank2 = Color(0xFFC7CAD1);
  static const rank3 = Color(0xFFCE8946);

  static const List<Color> goldGradient = [gold, Color(0xFFC98A2E)];
}

class AppRadius {
  AppRadius._();
  static const sm = 12.0;
  static const md = 20.0;
  static const lg = 28.0;
  static const pill = 999.0;
}

class AppSpacing {
  AppSpacing._();
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 40.0;
  static const xxl = 64.0;
}
