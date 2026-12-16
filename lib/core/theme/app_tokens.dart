import 'package:flutter/widgets.dart';

/// Design tokens from design/tokens/design-tokens.json (spacing, radii, sizes).

/// Spacing scale on a 4 dp grid.
abstract final class AppSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Phones narrower than this use the compact margin.
  static const double compactBreakpoint = 360;

  /// Horizontal screen margin: 12 dp under 360 dp width, otherwise 16 dp.
  static double screenMargin(BuildContext context) =>
      MediaQuery.sizeOf(context).width < compactBreakpoint ? md : lg;
}

/// Corner radii.
abstract final class AppRadius {
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double full = 999;

  /// The "−75%" loot tag: square-ish bottom-left corner.
  static const BorderRadius lootTag = BorderRadius.only(
    topLeft: Radius.circular(10),
    topRight: Radius.circular(10),
    bottomRight: Radius.circular(10),
    bottomLeft: Radius.circular(3),
  );
}

/// Fixed component sizes.
abstract final class AppSizes {
  static const double minTouch = 48;
  static const double chipHeight = 36;
  static const double searchHeight = 52;
  static const double primaryButtonHeight = 56;
  static const double navBarHeight = 80;
  static const double storeLogoTile = 40;
  static const double storeMonogramSmall = 20;
  static const double emptyStateDisc = 96;
  static const double watchlistThumb = 104;
  static const double watchlistThumbCompact = 88;

  /// Every game image uses Steam's header ratio (460×215).
  static const double thumbAspect = 460 / 215;

  /// From this width the deal list switches to two columns.
  static const double gridBreakpoint = 600;
}

/// Bundled font families (see pubspec.yaml → fonts).
abstract final class AppFonts {
  static const String display = 'SpaceGrotesk';
  static const String text = 'Inter';
}
