import 'package:flutter/material.dart';

import '../core/theme/app_tokens.dart';
import '../core/theme/loot_theme.dart';
import '../core/utils/formatters.dart';
import '../models/store.dart';
import '../models/watch_item.dart';
import 'game_image.dart';

/// One saved game: small image, title, current price and the price-drop chip
/// (or "Saved at $2.99 · no change").
class WatchTile extends StatelessWidget {
  const WatchTile({super.key, required this.item, required this.store, this.onTap});

  final WatchItem item;
  final Store? store;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final compact = MediaQuery.sizeOf(context).width < AppSpace.compactBreakpoint;
    final muted = text.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    final storeName = store?.storeName;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: compact ? AppSizes.watchlistThumbCompact : AppSizes.watchlistThumb,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: GameImage(url: item.imageUrl, fallbackUrl: item.thumb),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: text.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: AppSpace.xs),
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          formatPrice(item.currentPrice),
                          style: LootTheme.of(context).priceMedium
                              .copyWith(color: item.priceDropped ? scheme.primary : null),
                        ),
                        if (storeName != null) Text('best at $storeName', style: muted),
                      ],
                    ),
                    const SizedBox(height: AppSpace.xs),
                    if (item.priceDropped)
                      _DropChip(amount: item.dropAmount)
                    else
                      Text(_noDropText, style: muted),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String get _noDropText {
    final saved = 'Saved at ${formatPrice(item.priceWhenSaved)}';
    return item.currentPrice > item.priceWhenSaved + 0.005 ? '$saved · price went up' : '$saved · no change';
  }
}

class _DropChip extends StatelessWidget {
  const _DropChip({required this.amount});

  final double amount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.arrow_downward, size: 14, color: scheme.onPrimaryContainer),
            const SizedBox(width: AppSpace.xs),
            Flexible(
              child: Text(
                'Price dropped \u2212${formatMoney(amount)}',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: scheme.onPrimaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
