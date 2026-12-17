import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/stores/stores_cubit.dart';
import '../blocs/watchlist/watchlist_cubit.dart';
import '../core/routing/app_router.dart';
import '../core/theme/app_tokens.dart';
import '../models/store.dart';
import '../models/watch_item.dart';
import '../widgets/empty_view.dart';
import '../widgets/watch_tile.dart';

enum _WatchSort {
  recent('Recently saved'),
  biggestDrop('Biggest price drop'),
  lowestPrice('Lowest price');

  const _WatchSort(this.label);

  final String label;
}

/// Tab 2: saved games. Swipe left to remove (Undo in the SnackBar).
class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key, required this.onBrowseDeals});

  /// Switches the shell to the Deals tab (empty state button).
  final VoidCallback onBrowseDeals;

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  /// Display order only; the cubit's list is never reordered.
  _WatchSort _sort = _WatchSort.recent;

  List<WatchItem> _sorted(List<WatchItem> items) {
    final copy = [...items];
    switch (_sort) {
      case _WatchSort.recent:
        break; // the cubit keeps newest first
      case _WatchSort.biggestDrop:
        copy.sort((a, b) => b.dropAmount.compareTo(a.dropAmount));
      case _WatchSort.lowestPrice:
        copy.sort((a, b) => a.currentPrice.compareTo(b.currentPrice));
    }
    return copy;
  }

  @override
  Widget build(BuildContext context) {
    final margin = AppSpace.screenMargin(context);
    return SafeArea(
      bottom: false,
      child: BlocBuilder<WatchlistCubit, WatchlistState>(
        builder: (context, state) {
          if (state.items.isEmpty) return _EmptyWatchlist(onBrowseDeals: widget.onBrowseDeals);
          final items = _sorted(state.items);
          return RefreshIndicator(
            onRefresh: () => context.read<WatchlistCubit>().refreshPrices(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(margin, AppSpace.sm, AppSpace.xs, 0),
                  sliver: SliverToBoxAdapter(child: _header(context, state)),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(margin, AppSpace.md, margin, AppSpace.xl),
                  sliver: SliverList.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
                    itemBuilder: (context, i) => _DismissibleTile(item: items[i]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _header(BuildContext context, WatchlistState state) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    final games = state.count == 1 ? '1 game' : '${state.count} games';
    final cheaper = state.droppedCount == 0
        ? 'no price drops yet'
        : '${state.droppedCount} cheaper than when saved';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Watchlist', style: text.headlineSmall),
                  Text('$games · $cheaper', style: muted),
                ],
              ),
            ),
            PopupMenuButton<_WatchSort>(
              tooltip: 'Sort',
              icon: const Icon(Icons.sort),
              initialValue: _sort,
              onSelected: (sort) => setState(() => _sort = sort),
              itemBuilder: (_) => [
                for (final sort in _WatchSort.values) PopupMenuItem(value: sort, child: Text(sort.label)),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpace.md),
        Text('Swipe left on a game to remove it', style: muted),
      ],
    );
  }
}

class _DismissibleTile extends StatelessWidget {
  const _DismissibleTile({required this.item});

  final WatchItem item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey('watch-${item.gameID}'),
      direction: DismissDirection.endToStart,
      // Callback → read. The "Removed · Undo" SnackBar comes from the
      // BlocListener in app.dart, which reacts to the new state.
      onDismissed: (_) => context.read<WatchlistCubit>().remove(item.gameID),
      background: Container(
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: SizedBox(
          width: 104,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete_outline, color: scheme.onErrorContainer),
              const SizedBox(height: AppSpace.xs),
              Text(
                'Remove',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: scheme.onErrorContainer),
              ),
            ],
          ),
        ),
      ),
      child: BlocSelector<StoresCubit, StoresState, Store?>(
        selector: (stores) => stores.byId(item.bestStoreID),
        builder: (context, store) =>
            WatchTile(item: item, store: store, onTap: () => AppRouter.openWatchItem(context, item)),
      ),
    );
  }
}

class _EmptyWatchlist extends StatelessWidget {
  const _EmptyWatchlist({required this.onBrowseDeals});

  final VoidCallback onBrowseDeals;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.sizeOf(context).height - AppSizes.navBarHeight - 80,
        ),
        child: Center(
          child: EmptyView(
            icon: Icons.favorite,
            iconColor: primary,
            title: 'Nothing saved yet',
            message: TextSpan(
              children: [
                const TextSpan(text: 'Tap '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Icon(Icons.favorite_border, size: 16, color: primary),
                ),
                const TextSpan(text: ' on a deal. We’ll keep its price here and flag it when it drops.'),
              ],
            ),
            actionLabel: 'Browse deals',
            filledAction: true,
            onAction: onBrowseDeals,
          ),
        ),
      ),
    );
  }
}
