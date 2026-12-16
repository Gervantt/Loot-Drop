import 'package:flutter/material.dart';

import 'app_tokens.dart';

/// Type scale from design-tokens.json → typography.
/// Space Grotesk (display) for headings and prices, Inter for everything else.
abstract final class AppTypography {
  static const List<FontFeature> tabularFigures = [FontFeature.tabularFigures()];

  /// Space Grotesk Bold. `height` is line-height / font-size, as Flutter expects.
  static TextStyle display(double size, double line, {double letterSpacing = 0}) => TextStyle(
        fontFamily: AppFonts.display,
        fontSize: size,
        height: line / size,
        fontWeight: FontWeight.w700,
        letterSpacing: letterSpacing,
      );

  /// Inter at the given weight.
  static TextStyle text(double size, double line, FontWeight weight) => TextStyle(
        fontFamily: AppFonts.text,
        fontSize: size,
        height: line / size,
        fontWeight: weight,
      );

  static TextTheme textTheme(ColorScheme c) => TextTheme(
        displaySmall: display(36, 44, letterSpacing: -0.5),
        headlineSmall: display(24, 32),
        titleLarge: display(22, 28),
        titleMedium: text(16, 22, FontWeight.w600),
        titleSmall: text(14, 20, FontWeight.w600),
        bodyLarge: text(16, 24, FontWeight.w400),
        bodyMedium: text(14, 20, FontWeight.w400),
        bodySmall: text(12, 16, FontWeight.w400),
        labelLarge: text(14, 20, FontWeight.w600),
        labelMedium: text(12, 16, FontWeight.w600),
        labelSmall: text(11, 16, FontWeight.w700),
      ).apply(bodyColor: c.onSurface, displayColor: c.onSurface);
}
