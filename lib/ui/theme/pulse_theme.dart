import 'package:flutter/material.dart';

class AppColors {
  // ── Dark Backgrounds ──────────────────────────────────
  static const Color bgDark     = Color(0xFF0A0E1A);
  static const Color bgCard     = Color(0xFF111827);
  static const Color bgSurface  = Color(0xFF1C2333);
  static const Color bgElevated = Color(0xFF242D3F);

  // ── Light Backgrounds ─────────────────────────────────
  static const Color lBgDark     = Color(0xFFF8F9FA);
  static const Color lBgCard     = Color(0xFFFFFFFF);
  static const Color lBgSurface  = Color(0xFFF1F5F9);
  static const Color lBgElevated = Color(0xFFE2E8F0);

  // ── Brand / Status ────────────────────────────────────
  static const Color emergencyRed  = Color(0xFFFF3B3B);
  static const Color medicalBlue   = Color(0xFF2979FF);
  static const Color accentAmber   = Color(0xFFFFB300);
  static const Color accentGreen   = Color(0xFF00E676);
  static const Color accentPurple  = Color(0xFF7C4DFF);
  static const Color healthGreen   = Color(0xFF00C853);
  static const Color ambulanceBlue = Color(0xFF0288D1);
  static const Color medicalWhite  = Color(0xFFF1F5F9);
  static const Color successGreen  = Color(0xFF2E7D32);
  static const Color warningOrange = Color(0xFFE65100);
  static const Color infoBlue      = Color(0xFF0277BD);
  static const Color neutralGrey   = Color(0xFF546E7A);

  // ── Dark Text ─────────────────────────────────────────
  static const Color textPrimary   = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted     = Color(0xFF475569);

  // ── Light Text ────────────────────────────────────────
  static const Color lTextPrimary   = Color(0xFF0F172A);
  static const Color lTextSecondary = Color(0xFF475569);
  static const Color lTextMuted     = Color(0xFF94A3B8);

  // ── Dark UI Elements ──────────────────────────────────
  static const Color lightGreyBg  = Color(0xFF1C2333);
  static const Color cardBorder   = Color(0xFF2D3748);
  static const Color dividerColor = Color(0xFF1E2A3A);
  static const Color shimmerBase  = Color(0xFF1C2333);
  static const Color shimmerHigh  = Color(0xFF2D3748);

  // ── Light UI Elements ─────────────────────────────────
  static const Color lCardBorder   = Color(0xFFE2E8F0);
  static const Color lDividerColor = Color(0xFFCBD5E1);

  // ── Gradients ─────────────────────────────────────────
  static const List<Color> emergencyGradient = [
    Color(0xFFFF3B3B), Color(0xFFFF6B35),
  ];
  static const List<Color> blueGradient = [
    Color(0xFF1A237E), Color(0xFF2979FF),
  ];
  static const List<Color> greenGradient = [
    Color(0xFF00C853), Color(0xFF00E676),
  ];
  static const List<Color> amberGradient = [
    Color(0xFFFF8F00), Color(0xFFFFB300),
  ];
}

class PulseTheme {
  // ── Dark Theme ────────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgDark,
      colorScheme: const ColorScheme.dark(
        primary:   AppColors.emergencyRed,
        secondary: AppColors.medicalBlue,
        surface:   AppColors.bgCard,
        error:     AppColors.emergencyRed,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bgDark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
        iconTheme:
        IconThemeData(color: AppColors.textPrimary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bgSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
          const BorderSide(color: Color(0xFF2D3748)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
          const BorderSide(color: Color(0xFF2D3748)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
              color: AppColors.medicalBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
              color: AppColors.emergencyRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
              color: AppColors.emergencyRed, width: 1.5),
        ),
        labelStyle: const TextStyle(
            color: AppColors.textSecondary, fontSize: 14),
        hintStyle: const TextStyle(
            color: AppColors.textMuted, fontSize: 14),
        prefixIconColor: AppColors.textSecondary,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.emergencyRed,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5),
          padding:
          const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.bgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
              color: Color(0xFF1C2333)),
        ),
      ),
      dividerColor: AppColors.dividerColor,
      useMaterial3: true,
    );
  }

  // ── Light Theme ───────────────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lBgDark,
      colorScheme: const ColorScheme.light(
        primary:   AppColors.emergencyRed,
        secondary: AppColors.medicalBlue,
        surface:   AppColors.lBgCard,
        error:     AppColors.emergencyRed,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lBgCard,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.lTextPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
        iconTheme:
        IconThemeData(color: AppColors.lTextPrimary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lBgSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
              color: AppColors.lCardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
              color: AppColors.lCardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
              color: AppColors.medicalBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
              color: AppColors.emergencyRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
              color: AppColors.emergencyRed, width: 1.5),
        ),
        labelStyle: const TextStyle(
            color: AppColors.lTextSecondary, fontSize: 14),
        hintStyle: const TextStyle(
            color: AppColors.lTextMuted, fontSize: 14),
        prefixIconColor: AppColors.lTextSecondary,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.emergencyRed,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5),
          padding:
          const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.lBgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
              color: AppColors.lCardBorder),
        ),
      ),
      dividerColor: AppColors.lDividerColor,
      useMaterial3: true,
    );
  }
}