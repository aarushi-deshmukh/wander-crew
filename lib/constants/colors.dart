import 'package:flutter/material.dart';

class AppColors {
  AppColors._(); // prevents instantiation

  // Brand colors - Brown/Beige palette
  static const Color primary = Color(0xFF5a3d21); // Dark brown (like #5a3d21)
  static const Color secondary = Color(0xFFd2b595); // Warm tan (like #d2b595)

  // UI colors
  static const Color background = Color(0xFFF5F1EA); // Linen background (like #F5F1EA)
  static const Color surface = Color(0xFFFFFFFF); // White surface

  // Brown/Beige shades inspired by reference palettes
  static const Color linen = Color(0xFFF5F1EA); // Lightest - Linen
  static const Color khaki = Color(0xFFD7C9B8); // Light tan - Khaki
  static const Color camel = Color(0xFFB2967D); // Medium tan - Camel
  static const Color cocoa = Color(0xFF7D5A44); // Medium brown - Cocoa
  static const Color espresso = Color(0xFF4A342A); // Dark brown - Espresso

  // Additional palette shades
  static const Color lightBeige = Color(0xFFf4eddf); // Very light beige (#f4eddf)
  static const Color mediumBeige = Color(0xFFd2b595); // Medium beige (#d2b595)
  static const Color darkBrown = Color(0xFF5a3d21); // Dark chocolate brown (#5a3d21)
  static const Color warmBrown = Color(0xFFab7a44); // Warm caramel brown (#ab7a44)

  // Accent colors - Brown/Beige tones instead of blue
  static const Color accentLight = Color(0xFFE8D5C4); // Light peachy-beige for highlights
  static const Color accentMedium = Color(0xFFB2967D); // Camel for interactive elements
  static const Color accentDark = Color(0xFF7D5A44); // Cocoa for emphasis

  // Gradient colors for cards
  static const Color gradientStart = Color(0xFFE8D5C4); // Light beige
  static const Color gradientMid = Color(0xFFD2B595); // Medium tan
  static const Color gradientEnd = Color(0xFFB2967D); // Camel
  static const Color gradientBrown = Color(0xFF9D7F5F); // Warm brown
  static const Color gradientDarkBrown = Color(0xFF7D5A44); // Cocoa

  // Text colors
  static const Color textPrimary = Color(0xFF2D2520); // Dark brown for main text
  static const Color textSecondary = Color(0xFF6F5F54); // Medium brown
  static const Color textTertiary = Color(0xFF9E8B7E); // Light brown
  static const Color textOnDark = Color(0xFFF5F1EA); // Linen text on dark backgrounds
  static const Color textOnBrown = Color(0xFFFFFFFF); // White text on brown

  // Status colors - Earthy tones
  static const Color success = Color(0xFF7D9B6D); // Earthy green
  static const Color error = Color(0xFFB85C5C); // Muted terracotta
  static const Color warning = Color(0xFFD4A373); // Warm tan

  // Shadow and overlay
  static const Color shadow = Color(0x1A000000); // 10% black
  static const Color overlay = Color(0x4D2D2520); // 30% dark brown

  // Progress indicator
  static const Color progressBackground = Color(0xFFE8D5C4); // Light beige
  static const Color progressForeground = Color(0xFF7D5A44); // Cocoa brown

  // Interactive states
  static const Color buttonPrimary = Color(0xFF7D5A44); // Cocoa brown
  static const Color buttonSecondary = Color(0xFFB2967D); // Camel
  static const Color buttonTertiary = Color(0xFFE8D5C4); // Light beige

  // Hover and active states
  static const Color hoverLight = Color(0xFFD7C9B8); // Khaki
  static const Color hoverDark = Color(0xFF6F5344); // Darker cocoa
  static const Color activeState = Color(0xFF5a3d21); // Espresso-like dark brown
}