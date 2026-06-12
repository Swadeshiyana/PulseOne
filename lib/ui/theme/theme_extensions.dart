import 'package:flutter/material.dart';
import 'pulse_theme.dart';

extension ThemeContext on BuildContext {
  bool get isDark =>
      Theme.of(this).brightness == Brightness.dark;

  // Backgrounds
  Color get bgDark => isDark
      ? AppColors.bgDark
      : AppColors.lBgDark;

  Color get bgCard => isDark
      ? AppColors.bgCard
      : AppColors.lBgCard;

  Color get bgSurface => isDark
      ? AppColors.bgSurface
      : AppColors.lBgSurface;

  Color get bgElevated => isDark
      ? AppColors.bgElevated
      : AppColors.lBgElevated;

  // Text
  Color get textPrimary => isDark
      ? AppColors.textPrimary
      : AppColors.lTextPrimary;

  Color get textSecondary => isDark
      ? AppColors.textSecondary
      : AppColors.lTextSecondary;

  Color get textMuted => isDark
      ? AppColors.textMuted
      : AppColors.lTextMuted;

  // Borders
  Color get cardBorder => isDark
      ? AppColors.cardBorder
      : AppColors.lCardBorder;

  Color get divider => isDark
      ? AppColors.dividerColor
      : AppColors.lDividerColor;
}