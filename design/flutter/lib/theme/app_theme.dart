// LootDrop theme — generated from tokens/design-tokens.json.
// Written for Flutter 3.27+ (uses CardThemeData / WidgetStateProperty).
// On older Flutter: CardThemeData -> CardTheme, WidgetStateProperty -> MaterialStateProperty.
// Dependency: google_fonts.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Spacing scale (4 dp grid).
abstract final class AppSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Horizontal screen margin: 12 dp under 360 dp width, otherwise 16 dp.
  static double screenMargin(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 360 ? md : lg;
}

/// Corner radii.
abstract final class AppRadius {
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double full = 999;

  /// The "-75%" loot tag: square-ish bottom-left corner.
  static const BorderRadius lootTag = BorderRadius.only(
    topLeft: Radius.circular(10),
    topRight: Radius.circular(10),
    bottomRight: Radius.circular(10),
    bottomLeft: Radius.circular(3),
  );
}

abstract final class AppSizes {
  static const double minTouch = 48;
  static const double chipHeight = 36;
  static const double searchHeight = 52;
  static const double primaryButtonHeight = 56;
  static const double navBarHeight = 80;
  static const double thumbAspect = 460 / 215;
}

/// Extra brand colors + price text styles that Material's ColorScheme / TextTheme don't cover.
@immutable
class LootTheme extends ThemeExtension<LootTheme> {
  const LootTheme({
    required this.lootTag,
    required this.onLootTag,
    required this.imageScrim,
    required this.onImageScrim,
    required this.priceLarge,
    required this.priceMedium,
    required this.priceSmall,
    required this.lootTagText,
  });

  final Color lootTag;
  final Color onLootTag;
  final Color imageScrim;
  final Color onImageScrim;
  final TextStyle priceLarge; // deal card price 24/28
  final TextStyle priceMedium; // watchlist price 18/24
  final TextStyle priceSmall; // store row price 16/20
  final TextStyle lootTagText; // "-75%" 16/20

  static LootTheme of(BuildContext context) => Theme.of(context).extension<LootTheme>()!;

  @override
  LootTheme copyWith({
    Color? lootTag,
    Color? onLootTag,
    Color? imageScrim,
    Color? onImageScrim,
    TextStyle? priceLarge,
    TextStyle? priceMedium,
    TextStyle? priceSmall,
    TextStyle? lootTagText,
  }) =>
      LootTheme(
        lootTag: lootTag ?? this.lootTag,
        onLootTag: onLootTag ?? this.onLootTag,
        imageScrim: imageScrim ?? this.imageScrim,
        onImageScrim: onImageScrim ?? this.onImageScrim,
        priceLarge: priceLarge ?? this.priceLarge,
        priceMedium: priceMedium ?? this.priceMedium,
        priceSmall: priceSmall ?? this.priceSmall,
        lootTagText: lootTagText ?? this.lootTagText,
      );

  @override
  LootTheme lerp(ThemeExtension<LootTheme>? other, double t) {
    if (other is! LootTheme) return this;
    return LootTheme(
      lootTag: Color.lerp(lootTag, other.lootTag, t)!,
      onLootTag: Color.lerp(onLootTag, other.onLootTag, t)!,
      imageScrim: Color.lerp(imageScrim, other.imageScrim, t)!,
      onImageScrim: Color.lerp(onImageScrim, other.onImageScrim, t)!,
      priceLarge: TextStyle.lerp(priceLarge, other.priceLarge, t)!,
      priceMedium: TextStyle.lerp(priceMedium, other.priceMedium, t)!,
      priceSmall: TextStyle.lerp(priceSmall, other.priceSmall, t)!,
      lootTagText: TextStyle.lerp(lootTagText, other.lootTagText, t)!,
    );
  }
}

abstract final class AppTheme {
  static const ColorScheme darkScheme = ColorScheme(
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

  static const ColorScheme lightScheme = ColorScheme(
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

  static ThemeData get dark => _build(darkScheme);
  static ThemeData get light => _build(lightScheme);

  static TextStyle _grotesk(double size, double line, {double spacing = 0}) => GoogleFonts.spaceGrotesk(
        fontSize: size,
        height: line / size,
        fontWeight: FontWeight.w700,
        letterSpacing: spacing,
      );

  static TextStyle _inter(double size, double line, FontWeight weight) =>
      GoogleFonts.inter(fontSize: size, height: line / size, fontWeight: weight);

  static TextTheme _textTheme(ColorScheme c) => TextTheme(
        displaySmall: _grotesk(36, 44, spacing: -0.5),
        headlineSmall: _grotesk(24, 32),
        titleLarge: _grotesk(22, 28),
        titleMedium: _inter(16, 22, FontWeight.w600),
        titleSmall: _inter(14, 20, FontWeight.w600),
        bodyLarge: _inter(16, 24, FontWeight.w400),
        bodyMedium: _inter(14, 20, FontWeight.w400),
        bodySmall: _inter(12, 16, FontWeight.w400),
        labelLarge: _inter(14, 20, FontWeight.w600),
        labelMedium: _inter(12, 16, FontWeight.w600),
        labelSmall: _inter(11, 16, FontWeight.w700),
      ).apply(bodyColor: c.onSurface, displayColor: c.onSurface);

  static ThemeData _build(ColorScheme c) {
    final text = _textTheme(c);
    const tabular = [FontFeature.tabularFigures()];
    final loot = LootTheme(
      lootTag: const Color(0xFFFFB13D),
      onLootTag: const Color(0xFF2B1800),
      imageScrim: const Color(0x8C14110F),
      onImageScrim: Colors.white,
      priceLarge: _grotesk(24, 28).copyWith(color: c.onSurface, fontFeatures: tabular),
      priceMedium: _grotesk(18, 24).copyWith(color: c.onSurface, fontFeatures: tabular),
      priceSmall: _grotesk(16, 20).copyWith(color: c.onSurface, fontFeatures: tabular),
      lootTagText: _grotesk(16, 20).copyWith(color: const Color(0xFF2B1800)),
    );
    const stadium = StadiumBorder();

    return ThemeData(
      useMaterial3: true,
      colorScheme: c,
      brightness: c.brightness,
      scaffoldBackgroundColor: c.surface,
      textTheme: text,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      extensions: [loot],
      cardTheme: CardThemeData(
        color: c.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: BorderSide(color: c.outlineVariant),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: AppSizes.navBarHeight,
        backgroundColor: c.surfaceContainer,
        indicatorColor: c.primaryContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => text.labelMedium!.copyWith(
            color: s.contains(WidgetState.selected) ? c.onSurface : c.onSurfaceVariant,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 24,
            color: s.contains(WidgetState.selected) ? c.onPrimaryContainer : c.onSurfaceVariant,
          ),
        ),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: c.primary,
        textColor: c.onPrimary,
        textStyle: text.labelSmall,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: c.primaryContainer,
        checkmarkColor: c.onPrimaryContainer,
        labelStyle: _inter(13, 16, FontWeight.w600).copyWith(color: c.onSurface),
        secondaryLabelStyle: _inter(13, 16, FontWeight.w600).copyWith(color: c.onPrimaryContainer),
        side: WidgetStateBorderSide.resolveWith(
          (s) => s.contains(WidgetState.selected) ? BorderSide.none : BorderSide(color: c.outline),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6), // -> 36 dp tall
        showCheckmark: true,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceContainer,
        hintStyle: text.bodyLarge!.copyWith(color: c.onSurfaceVariant),
        prefixIconColor: c.onSurfaceVariant,
        suffixIconColor: c.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
          borderSide: BorderSide(color: c.primary, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          minimumSize: const Size(64, AppSizes.minTouch),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: stadium,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.primary,
          minimumSize: const Size(64, AppSizes.minTouch),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          side: BorderSide(color: c.outline),
          shape: stadium,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.primary,
          minimumSize: const Size(48, AppSizes.minTouch),
          shape: stadium,
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: c.onSurfaceVariant,
          minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        elevation: 3,
        extendedTextStyle: _inter(15, 20, FontWeight.w600),
        extendedPadding: const EdgeInsetsDirectional.only(start: 16, end: 20),
        extendedIconLabelSpacing: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.onPrimary : c.onSurfaceVariant,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.primary : c.surfaceContainerHigh,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.primary : c.onSurfaceVariant,
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.onSurfaceVariant,
        titleTextStyle: text.bodyLarge!.copyWith(fontWeight: FontWeight.w500),
        subtitleTextStyle: text.bodyMedium!.copyWith(color: c.onSurfaceVariant),
        minVerticalPadding: 8,
      ),
      dividerTheme: DividerThemeData(color: c.outlineVariant, thickness: 1, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primary,
        refreshBackgroundColor: c.surfaceContainerHigh,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.inverseSurface,
        contentTextStyle: text.bodyMedium!.copyWith(color: c.onInverseSurface),
        actionTextColor: c.inversePrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.surface,
        foregroundColor: c.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.headlineSmall,
      ),
    );
  }
}
