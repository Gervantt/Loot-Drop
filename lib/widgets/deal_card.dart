import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/stores/stores_cubit.dart';
import '../blocs/watchlist/watchlist_cubit.dart';
import '../core/theme/app_tokens.dart';
import '../core/theme/loot_theme.dart';
import '../core/utils/formatters.dart';
import '../models/deal.dart';
import '../models/store.dart';
import '../models/watch_item.dart';
import 'game_image.dart';
import 'game_meta.dart';
import 'price_tag.dart';
import 'store_tile.dart';

/// One deal in the feed: image with discount tag, title, store/rating meta,
/// prices. No fixed heights anywhere, so text can grow without overflow.
class DealCard extends StatelessWidget {
  const DealCard({super.key, required this.deal, this.onTap});

  final Deal deal;
  final VoidCallback? onTap;

  static String heroTag(String gameID) => 'deal-image-$gameID';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                Hero(
                  tag: heroTag(deal.gameID),
                  child: GameImage(url: deal.imageUrl, fallbackUrl: deal.thumb),
                ),
                if (deal.savingsPercent > 0)
                  Positioned(left: 12, top: 12, child: LootTag(percent: deal.savingsPercent)),
                Positioned(right: 6, top: 6, child: _HeartButton(deal: deal)),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.md, AppSpace.lg, AppSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(deal.title, style: text.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: AppSpace.sm),
                  _MetaRow(deal: deal),
                  const SizedBox(height: AppSpace.sm),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpace.sm,
                    runSpacing: AppSpace.xs,
                    children: [
                      PriceTag(price: deal.salePrice, normalPrice: deal.normalPrice),
                      if (deal.savedAmount > 0)
                        Text(
                          'Save ${formatMoney(deal.savedAmount)}',
                          style: text.labelMedium?.copyWith(color: scheme.primary),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Store tile + name · rating · MC chip, wrapping onto more lines if needed.
class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.deal});

  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    final rating = deal.steamRatingText;
    return Wrap(
      spacing: AppSpace.md,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // Rebuilds only when THIS card's store changes (e.g. the list arrives).
        BlocSelector<StoresCubit, StoresState, Store?>(
          selector: (state) => state.byId(deal.storeID),
          builder: (context, store) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              StoreTile(store: store, size: AppSizes.storeMonogramSmall, useLogo: false),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  store?.storeName ?? 'Store',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: color),
                ),
              ),
            ],
          ),
        ),
        if (rating != null) RatingLabel(text: rating),
        if (deal.metacriticScore > 0) McChip(score: deal.metacriticScore),
      ],
    );
  }
}

/// Round heart on the image: outline when not saved, amber when saved.
class _HeartButton extends StatelessWidget {
  const _HeartButton({required this.deal});

  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final loot = LootTheme.of(context);
    // In build → BlocSelector: rebuilds only when THIS game's saved flag changes.
    return BlocSelector<WatchlistCubit, WatchlistState, bool>(
      selector: (state) => state.contains(deal.gameID),
      builder: (context, saved) => Material(
        color: loot.imageScrim,
        shape: const CircleBorder(),
        child: IconButton(
          tooltip: saved ? 'Remove from Watchlist' : 'Add to Watchlist',
          icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
          color: saved ? loot.lootTag : loot.onImageScrim,
          // In a callback → context.read: no rebuild subscription.
          onPressed: () => context.read<WatchlistCubit>().toggle(WatchItem.fromDeal(deal)),
        ),
      ),
    );
  }
}
