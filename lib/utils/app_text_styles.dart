import 'package:flutter/material.dart';

class AppTextStyles {
  static TextTheme forBrightness(Brightness brightness) {
    final foreground = brightness == Brightness.dark
        ? const Color(0xFFF4E8E5)
        : const Color(0xFF2B2021);
    final secondary = brightness == Brightness.dark
        ? const Color(0xFFB9AAA7)
        : const Color(0xFF6D5B5B);
    final base = brightness == Brightness.dark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;

    return base
        .apply(bodyColor: foreground, displayColor: foreground)
        .copyWith(
          displayLarge: base.displayLarge?.copyWith(
            fontSize: 56,
            fontWeight: FontWeight.w600,
            letterSpacing: -1.6,
            height: 1.04,
          ),
          displayMedium: base.displayMedium?.copyWith(
            fontSize: 44,
            fontWeight: FontWeight.w600,
            letterSpacing: -1.1,
            height: 1.08,
          ),
          displaySmall: base.displaySmall?.copyWith(
            fontSize: 36,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.8,
            height: 1.12,
          ),
          headlineLarge: base.headlineLarge?.copyWith(
            fontSize: 32,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.6,
            height: 1.15,
          ),
          headlineMedium: base.headlineMedium?.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.35,
            height: 1.2,
          ),
          headlineSmall: base.headlineSmall?.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
            height: 1.25,
          ),
          titleLarge: base.titleLarge?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
          titleMedium: base.titleMedium?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 1.35,
          ),
          titleSmall: base.titleSmall?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.35,
          ),
          bodyLarge: base.bodyLarge?.copyWith(fontSize: 16, height: 1.5),
          bodyMedium: base.bodyMedium?.copyWith(
            fontSize: 14,
            height: 1.5,
            color: secondary,
          ),
          bodySmall: base.bodySmall?.copyWith(
            fontSize: 12,
            height: 1.45,
            color: secondary,
          ),
          labelLarge: base.labelLarge?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
          labelMedium: base.labelMedium?.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.25,
          ),
          labelSmall: base.labelSmall?.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
          ),
        );
  }
}
