import 'package:flutter/material.dart';

/// Color tokens for both themes (design/tokens/design-tokens.json → color).
/// Widgets never use these directly: they read Theme.of(context).colorScheme
/// or LootTheme.of(context), so switching theme recolors everything.
abstract final class AppColors {
  /// Brand amber used for the loot tag in both themes.
  static const Color lootTag = Color(0xFFFFB13D);
  static const Color onLootTag = Color(0xFF2B1800);

  /// #14110F at 55 % alpha, behind icons drawn on top of images.
  static const Color imageScrim = Color(0x8C14110F);
  static const Color onImageScrim = Color(0xFFFFFFFF);

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFFFB13D),
    onPrimary: Color(0xFF2B1800),
    primaryContainer: Color(0xFF4D3210),
    onPrimaryContainer: Color(0xFFFFDDB0),
    secondary: Color(0xFFFFB13D),
    onSecondary: Color(0xFF2B1800),
    secondaryContainer: Color(0xFF4D3210),
    onSecondaryContainer: Color(0xFFFFDDB0),
    error: Color(0xFFFF8A7A),
    onError: Color(0xFF4A0E08),
    errorContainer: Color(0xFF5C1F17),
    onErrorContainer: Color(0xFFFFDAD4),
    surface: Color(0xFF14110F),
    onSurface: Color(0xFFF4EEE7),
    onSurfaceVariant: Color(0xFFBDB2A6),
    surfaceContainerLowest: Color(0xFF0F0D0B),
    surfaceContainerLow: Color(0xFF1C1916),
    surfaceContainer: Color(0xFF26221E),
    surfaceContainerHigh: Color(0xFF312C27),
    surfaceContainerHighest: Color(0xFF3B352F),
    outline: Color(0xFF5A5149),
    outlineVariant: Color(0xFF2E2925),
    inverseSurface: Color(0xFFF4EEE7),
    onInverseSurface: Color(0xFF1F1A16),
    inversePrimary: Color(0xFFA64B00),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Colors.transparent,
  );

  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFFA64B00),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFFFDDB8),
    onPrimaryContainer: Color(0xFF3B1D00),
    secondary: Color(0xFFA64B00),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFFDDB8),
    onSecondaryContainer: Color(0xFF3B1D00),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: Color(0xFFFAF6F1),
    onSurface: Color(0xFF1F1A16),
    onSurfaceVariant: Color(0xFF62574C),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFFFFFF),
    surfaceContainer: Color(0xFFF3EDE5),
    surfaceContainerHigh: Color(0xFFEAE2D8),
    surfaceContainerHighest: Color(0xFFE2D9CE),
    outline: Color(0xFFB5A898),
    outlineVariant: Color(0xFFE6DDD2),
    inverseSurface: Color(0xFF1F1A16),
    onInverseSurface: Color(0xFFF4EEE7),
    inversePrimary: Color(0xFFFFB13D),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Colors.transparent,
  );
}
