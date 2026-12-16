import 'package:flutter/material.dart';

/// Colours from PRD section 6.
class SurakshaColors {
  static const primary = Color(0xFFD32F2F);
  static const accent = Color(0xFFFF6D00);
  static const success = Color(0xFF2E7D32);
  static const background = Color(0xFFFFF8F1);
  static const text = Color(0xFF212121);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: SurakshaColors.primary,
    primary: SurakshaColors.primary,
    secondary: SurakshaColors.accent,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: SurakshaColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: SurakshaColors.background,
      foregroundColor: SurakshaColors.text,
      centerTitle: false,
    ),
    // Large touch targets and readable text for older adults.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 56),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(fontSize: 18, color: SurakshaColors.text),
      bodyMedium: TextStyle(fontSize: 16, color: SurakshaColors.text),
      titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    ),
  );
}
