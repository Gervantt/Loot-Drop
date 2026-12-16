import 'package:flutter/material.dart';

import '../core/theme/app_tokens.dart';
import '../core/theme/loot_theme.dart';
import '../core/utils/formatters.dart';

/// Sale price, the normal price struck through next to it. A [Wrap], so on a
/// narrow screen or with big text the old price moves to the next line.
class PriceTag extends StatelessWidget {
  const PriceTag({super.key, required this.price, this.normalPrice, this.priceStyle, this.oldPriceSize = 14});

  final double price;
  final double? normalPrice;

  /// Defaults to LootTheme.priceLarge (24/28).
  final TextStyle? priceStyle;
  final double oldPriceSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final old = normalPrice;
    return Wrap(
      spacing: AppSpace.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(formatPrice(price), style: priceStyle ?? LootTheme.of(context).priceLarge),
        if (old != null && old > price)
          Text(
            formatMoney(old),
            style: TextStyle(
              fontSize: oldPriceSize,
              color: scheme.onSurfaceVariant,
              decoration: TextDecoration.lineThrough,
              decorationColor: scheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// The amber "−75%" tag drawn on top of a game image.
class LootTag extends StatelessWidget {
  const LootTag({super.key, required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final loot = LootTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: loot.lootTag,
        borderRadius: AppRadius.lootTag,
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 4, offset: Offset(0, 1))],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(formatDiscount(percent), style: loot.lootTagText),
      ),
    );
  }
}

/// Small "−75%" badge used in store rows.
class DiscountBadge extends StatelessWidget {
  const DiscountBadge({super.key, required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        child: Text(
          formatDiscount(percent),
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: scheme.onPrimaryContainer),
        ),
      ),
    );
  }
}
