import 'package:flutter/material.dart';

import '../core/theme/app_tokens.dart';
import '../core/theme/loot_theme.dart';
import '../models/store.dart';
import '../models/store_price.dart';
import 'price_tag.dart';
import 'store_tile.dart';

/// One store in the detail screen: logo, name, prices and an "Open" button.
class StorePriceRow extends StatelessWidget {
  const StorePriceRow({
    super.key,
    required this.price,
    required this.store,
    required this.isBest,
    required this.onOpen,
  });

  final StorePrice price;

  /// null while the store list is loading.
  final Store? store;
  final bool isBest;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, AppSpace.md, AppSpace.sm, AppSpace.md),
      child: Row(
        children: [
          StoreTile(store: store),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        store?.storeName ?? 'Store #${price.storeID}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    if (isBest) ...[
                      const SizedBox(width: 6),
                      Text(
                        'Best',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: scheme.primary),
                      ),
                    ],
                  ],
                ),
                Wrap(
                  spacing: AppSpace.sm,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    PriceTag(
                      price: price.price,
                      normalPrice: price.retailPrice,
                      priceStyle: LootTheme.of(context).priceSmall,
                      oldPriceSize: 12,
                    ),
                    if (price.savingsPercent > 0) DiscountBadge(percent: price.savingsPercent),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          OutlinedButton(
            onPressed: onOpen,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [Text('Open'), SizedBox(width: 6), Icon(Icons.open_in_new, size: 16)],
            ),
          ),
        ],
      ),
    );
  }
}
