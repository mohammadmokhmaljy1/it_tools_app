import 'package:flutter/material.dart';

class AppSemanticColors {
  final Color bgPage;
  final Color bgSurface;
  final Color bgSubtle;
  final Color borderDefault;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textOnBrand;
  final Color brandBlue;
  final Color actionDisabled;
  final Color statusInfo;
  final Color statusInfoBg;
  final Color statusWarning;
  final Color statusWarningBg;
  final Color statusDanger;
  final Color statusDangerBg;

  const AppSemanticColors({
    required this.bgPage,
    required this.bgSurface,
    required this.bgSubtle,
    required this.borderDefault,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textOnBrand,
    required this.brandBlue,
    required this.actionDisabled,
    required this.statusInfo,
    required this.statusInfoBg,
    required this.statusWarning,
    required this.statusWarningBg,
    required this.statusDanger,
    required this.statusDangerBg,
  });

  static const light = AppSemanticColors(
    bgPage: Color(0xFFF4FBFF),
    bgSurface: Colors.white,
    bgSubtle: Color(0xFFF1F5F9),
    borderDefault: Color(0xFFE2EEF5),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textTertiary: Color(0xFF64748B),
    textOnBrand: Colors.white,
    brandBlue: Color(0xFF0578B7),
    actionDisabled: Color(0xFFCBD5E1),
    statusInfo: Color(0xFF0578B7),
    statusInfoBg: Color(0xFFE0F2FE),
    statusWarning: Color(0xFFD97706),
    statusWarningBg: Color(0xFFFEF3C7),
    statusDanger: Color(0xFFD32F2F),
    statusDangerBg: Color(0xFFFFEBEE),
  );

  static const dark = AppSemanticColors(
    bgPage: Color(0xFF0F172A),
    bgSurface: Color(0xFF1E293B),
    bgSubtle: Color(0xFF162032),
    borderDefault: Color(0xFF334155),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    textTertiary: Color(0xFF64748B),
    textOnBrand: Colors.white,
    brandBlue: Color(0xFF38BDF8),
    actionDisabled: Color(0xFF475569),
    statusInfo: Color(0xFF38BDF8),
    statusInfoBg: Color(0xFF0C2D48),
    statusWarning: Color(0xFFFBBF24),
    statusWarningBg: Color(0xFF3B2A0C),
    statusDanger: Color(0xFFF87171),
    statusDangerBg: Color(0xFF3F1518),
  );
}

extension AppThemeColorsContext on BuildContext {
  AppSemanticColors get colors => Theme.of(this).brightness == Brightness.dark
      ? AppSemanticColors.dark
      : AppSemanticColors.light;
}
