import 'package:flutter/material.dart';

/// WanderCrew Design System — Color Palette
/// Warm travel-inspired browns, ambers & terracottas
class AppColors {
  AppColors._();

  // ── Brand Core ───────────────────────────────────────────
  static const Color primary        = Color(0xFF5A3D21); // Espresso brown
  static const Color primaryLight   = Color(0xFF7D5A44); // Cocoa
  static const Color primaryLighter = Color(0xFFB2967D); // Camel
  static const Color secondary      = Color(0xFFD2B595); // Warm tan
  static const Color accent         = Color(0xFFE07B39); // Amber orange
  static const Color accentLight    = Color(0xFFFAE5D3); // Peach tint

  // ── Backgrounds ──────────────────────────────────────────
  static const Color background     = Color(0xFFF5F1EA); // Linen
  static const Color surface        = Color(0xFFFFFFFF); // White
  static const Color surfaceVariant = Color(0xFFF9F5EF); // Cream
  static const Color card           = Color(0xFFFFFFFF); // Card surface

  // ── Brown Shades ─────────────────────────────────────────
  static const Color linen          = Color(0xFFF5F1EA);
  static const Color khaki          = Color(0xFFD7C9B8);
  static const Color camel          = Color(0xFFB2967D);
  static const Color cocoa          = Color(0xFF7D5A44);
  static const Color espresso       = Color(0xFF4A342A);
  static const Color darkBrown      = Color(0xFF2D1B11);

  // ── Beige Palette ────────────────────────────────────────
  static const Color lightBeige     = Color(0xFFF4EDDF);
  static const Color mediumBeige    = Color(0xFFD2B595);
  static const Color warmBrown      = Color(0xFFAB7A44);

  // ── Interactive ──────────────────────────────────────────
  static const Color accentDark     = Color(0xFF7D5A44);
  static const Color accentMedium   = Color(0xFFB2967D);
  static const Color buttonPrimary  = Color(0xFF5A3D21);

  // ── Text ─────────────────────────────────────────────────
  static const Color textPrimary    = Color(0xFF2D2520);
  static const Color textSecondary  = Color(0xFF6F5F54);
  static const Color textTertiary   = Color(0xFF9E8B7E);
  static const Color textOnDark     = Color(0xFFF5F1EA);
  static const Color textOnBrown    = Color(0xFFFFFFFF);
  static const Color textHint       = Color(0xFFB8A99C);

  // ── Status ───────────────────────────────────────────────
  static const Color success        = Color(0xFF7D9B6D); // Earthy green
  static const Color error          = Color(0xFFB85C5C); // Terracotta red
  static const Color warning        = Color(0xFFD4A373); // Amber
  static const Color info           = Color(0xFF6B8CAE); // Slate blue

  // ── Borders & Dividers ───────────────────────────────────
  static const Color border         = Color(0xFFE5DDD5);
  static const Color divider        = Color(0xFFF0EBE3);
  static const Color shadow         = Color(0x1A2D2520);

  // ── Overlay ──────────────────────────────────────────────
  static const Color overlay        = Color(0x4D2D2520);
  static const Color overlayLight   = Color(0x20FFFFFF);

  // ── Progress ─────────────────────────────────────────────
  static const Color progressBg     = Color(0xFFE8D5C4);
  static const Color progressFg     = Color(0xFF7D5A44);

  // ── Category Colors (Expenses) ───────────────────────────
  static const Color catFood        = Color(0xFFE07B39); // Orange
  static const Color catTravel      = Color(0xFF6B8CAE); // Blue
  static const Color catStay        = Color(0xFF7D9B6D); // Green
  static const Color catShopping    = Color(0xFFAB7A44); // Brown
  static const Color catActivities  = Color(0xFF9B6B9B); // Purple
  static const Color catMisc        = Color(0xFF9E8B7E); // Gray-brown

  // ── Story Ring Colors ────────────────────────────────────
  static const List<Color> storyGradient = [
    Color(0xFFE07B39),
    Color(0xFF5A3D21),
  ];

  // ── Gradient Presets ─────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF7D5A44), Color(0xFF5A3D21)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Colors.transparent, Color(0xCC2D1B11)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFFE07B39), Color(0xFFAB7A44)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Interactive States ───────────────────────────────────
  static const Color hoverLight     = Color(0xFFD7C9B8);
  static const Color hoverDark      = Color(0xFF6F5344);
  static const Color activeState    = Color(0xFF5A3D21);
  static const Color disabledBg     = Color(0xFFE5DDD5);
  static const Color disabledText   = Color(0xFFB8A99C);

  // Category color helper
  static Color categoryColor(String category) {
    switch (category) {
      case 'food':       return catFood;
      case 'travel':     return catTravel;
      case 'stay':       return catStay;
      case 'shopping':   return catShopping;
      case 'activities': return catActivities;
      default:           return catMisc;
    }
  }
}
