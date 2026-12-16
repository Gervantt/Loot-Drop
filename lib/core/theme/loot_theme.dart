import 'package:flutter/material.dart';

/// Brand colors and price text styles that Material's ColorScheme and
/// TextTheme don't cover. Read it with `LootTheme.of(context)`.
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
  final TextStyle lootTagText; // "−75%" 16/20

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
  }) {
    return LootTheme(
      lootTag: lootTag ?? this.lootTag,
      onLootTag: onLootTag ?? this.onLootTag,
      imageScrim: imageScrim ?? this.imageScrim,
      onImageScrim: onImageScrim ?? this.onImageScrim,
      priceLarge: priceLarge ?? this.priceLarge,
      priceMedium: priceMedium ?? this.priceMedium,
      priceSmall: priceSmall ?? this.priceSmall,
      lootTagText: lootTagText ?? this.lootTagText,
    );
  }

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
