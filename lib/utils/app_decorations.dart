import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppDecorations {
  static BoxDecoration glass(
    BuildContext context, {
    double radius = 22,
    Color? color,
  }) {
    final brightness = Theme.of(context).brightness;
    final outline = brightness == Brightness.dark
        ? AppColors.platinum.withValues(alpha: 0.14)
        : AppColors.lightBurgundy.withValues(alpha: 0.13);

    return BoxDecoration(
      color: color ?? AppColors.cardFor(brightness),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: outline),
    );
  }

  static BoxDecoration spotlight(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: isDark ? AppColors.deepBurgundy : const Color(0xFFF4E1DC),
      borderRadius: BorderRadius.circular(26),
      border: Border.all(
        color: isDark
            ? AppColors.coral.withValues(alpha: 0.28)
            : AppColors.lightCrimson.withValues(alpha: 0.2),
      ),
    );
  }

  static BoxDecoration navigation(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: isDark ? AppColors.charcoal : AppColors.lightSurface,
      borderRadius: BorderRadius.circular(26),
      border: Border.all(
        color: isDark
            ? AppColors.platinum.withValues(alpha: 0.16)
            : AppColors.lightOutline,
      ),
    );
  }
}
