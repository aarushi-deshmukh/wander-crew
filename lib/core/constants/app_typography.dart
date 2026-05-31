import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// WanderCrew Text Styles — Poppins typeface
class AppTypography {
  AppTypography._();

  // ── Display ───────────────────────────────────────────────
  static TextStyle get displayLg => GoogleFonts.poppins(
    fontSize: 34, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
    letterSpacing: -0.5, height: 1.2,
  );
  static TextStyle get displayMd => GoogleFonts.poppins(
    fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
    letterSpacing: -0.3, height: 1.25,
  );

  // ── Headlines ─────────────────────────────────────────────
  static TextStyle get headlineLg => GoogleFonts.poppins(
    fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
    height: 1.3,
  );
  static TextStyle get headlineMd => GoogleFonts.poppins(
    fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
    height: 1.35,
  );
  static TextStyle get headlineSm => GoogleFonts.poppins(
    fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
    height: 1.4,
  );

  // ── Titles ────────────────────────────────────────────────
  static TextStyle get titleLg => GoogleFonts.poppins(
    fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
    height: 1.4,
  );
  static TextStyle get titleMd => GoogleFonts.poppins(
    fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
    height: 1.4,
  );
  static TextStyle get titleSm => GoogleFonts.poppins(
    fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
    height: 1.4,
  );

  // ── Body ──────────────────────────────────────────────────
  static TextStyle get bodyLg => GoogleFonts.poppins(
    fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textPrimary,
    height: 1.5,
  );
  static TextStyle get bodyMd => GoogleFonts.poppins(
    fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textPrimary,
    height: 1.5,
  );
  static TextStyle get bodySm => GoogleFonts.poppins(
    fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
    height: 1.5,
  );
  static TextStyle get bodyXs => GoogleFonts.poppins(
    fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
    height: 1.5,
  );

  // ── Labels ────────────────────────────────────────────────
  static TextStyle get labelLg => GoogleFonts.poppins(
    fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary,
    letterSpacing: 0.1,
  );
  static TextStyle get labelMd => GoogleFonts.poppins(
    fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary,
    letterSpacing: 0.1,
  );
  static TextStyle get labelSm => GoogleFonts.poppins(
    fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textTertiary,
    letterSpacing: 0.8,
  );

  // ── Captions ─────────────────────────────────────────────
  static TextStyle get caption => GoogleFonts.poppins(
    fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textTertiary,
    height: 1.4,
  );
  static TextStyle get captionBold => GoogleFonts.poppins(
    fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary,
    height: 1.4,
  );

  // ── Buttons ───────────────────────────────────────────────
  static TextStyle get buttonLg => GoogleFonts.poppins(
    fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white,
    letterSpacing: 0.3,
  );
  static TextStyle get buttonMd => GoogleFonts.poppins(
    fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white,
    letterSpacing: 0.2,
  );

  // ── On-Dark ───────────────────────────────────────────────
  static TextStyle get onDarkTitle => GoogleFonts.poppins(
    fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white,
    height: 1.3,
  );
  static TextStyle get onDarkBody => GoogleFonts.poppins(
    fontSize: 14, fontWeight: FontWeight.w400, color: Colors.white70,
    height: 1.5,
  );
  static TextStyle get onDarkCaption => GoogleFonts.poppins(
    fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white60,
    letterSpacing: 0.5,
  );

  // ── TextTheme for MaterialApp ─────────────────────────────
  static TextTheme get textTheme => GoogleFonts.poppinsTextTheme().copyWith(
    displayLarge:  GoogleFonts.poppins(fontSize: 34, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    displayMedium: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    displaySmall:  GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    headlineLarge: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    headlineMedium:GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    headlineSmall: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    titleLarge:    GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    titleMedium:   GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
    titleSmall:    GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
    bodyLarge:     GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textPrimary),
    bodyMedium:    GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textPrimary),
    bodySmall:     GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.textSecondary),
    labelLarge:    GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    labelMedium:   GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
    labelSmall:    GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textTertiary),
  );
}
