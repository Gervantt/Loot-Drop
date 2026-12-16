import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/deals/deals_bloc.dart';
import '../core/routing/app_router.dart';
import '../core/theme/app_tokens.dart';
import '../models/deal.dart';
import '../widgets/deal_card.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/fill_remaining_sliver.dart';
import '../widgets/offline_banner.dart';
import '../widgets/skeleton_card.dart';

/// Tab 1: the deal feed. Header, then one of the DealsBloc states.
class DealsScreen extends StatefulWidget {
  const DealsScreen({super.key});

  @override
  State<DealsScreen> createState() => _DealsScreenState();
}

class _DealsScreenState extends State<DealsScreen> {
  /// Start loading the next page this many pixels before the end.
  static const double _loadMoreThreshold = 600;

  /// Callback → context.read (never watch outside build).
  Future<void> _onRefresh() {
    final event = DealsRefreshed();
    context.read<DealsBloc>().add(event);
    return event.completer.future; // spinner hides when the bloc is done
  }

  bool _onScroll(ScrollNotification notification) {
    // depth 0 = the feed itself, not the horizontal chip rows inside it.
    if (notification.depth != 0 || notification.metrics.extentAfter > _loadMoreThreshold) return false;
    final bloc = context.read<DealsBloc>();
    final state = bloc.state;
    if (state is DealsLoaded && state.hasMore && !state.isLoadingMore && !state.loadMoreFailed) {
      bloc.add(const DealsNextPageRequested());
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final margin = AppSpace.screenMargin(context);
    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Wide screens (tablets, landscape) get a 2-column grid.
          final columns = constraints.maxWidth >= AppSizes.gridBreakpoint ? 2 : 1;
          return NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(margin, AppSpace.sm, margin, 0),
                    sliver: const SliverToBoxAdapter(child: _DealsHeader()),
                  ),
                  BlocBuilder<DealsBloc, DealsState>(
                    builder: (context, state) => switch (state) {
                      DealsLoading() => _SkeletonList(margin: margin, columns: columns),
                      DealsLoaded() => _DealsList(state: state, margin: margin, columns: columns),
                      DealsError(:final message) => FillRemainingSliver(
                        child: ErrorView(
                          message: message,
                          onRetry: () => context.read<DealsBloc>().add(const DealsRetryPressed()),
                        ),
                      ),
                      DealsEmpty() => const FillRemainingSliver(
                        child: EmptyView(
                          icon: Icons.search_off,
                          title: 'No deals found',
                          message: TextSpan(text: 'Nothing matches right now. Pull down to refresh.'),
                        ),
                      ),
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// App icon + "LootDrop".
class _DealsHeader extends StatelessWidget {
  const _DealsHeader();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: Image.asset('assets/icon/app_icon_rounded.png', width: 28, height: 28),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              'LootDrop',
              style: Theme.of(context).textTheme.titleLarge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonList extends StatelessWidget {
  const _SkeletonList({required this.margin, required this.columns});

  final double margin;
  final int columns;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(margin, AppSpace.lg, margin, AppSpace.xl),
      sliver: SliverList.separated(
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpace.lg),
        itemBuilder: (_, _) => _Row(columns: columns, children: List.filled(columns, const SkeletonCard())),
      ),
    );
  }
}

/// Offline banner (when showing the cache), cards, and the load-more footer.
class _DealsList extends StatelessWidget {
  const _DealsList({required this.state, required this.margin, required this.columns});

  final DealsLoaded state;
  final double margin;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final deals = state.deals;
    final rows = (deals.length / columns).ceil();
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(margin, AppSpace.lg, margin, AppSpace.xl),
      sliver: SliverMainAxisGroup(
        slivers: [
          if (state.isOffline)
            SliverPadding(
              padding: const EdgeInsets.only(bottom: AppSpace.lg),
              sliver: SliverToBoxAdapter(
                child: OfflineBanner(
                  updatedAt: state.updatedAt,
                  onRetry: () => context.read<DealsBloc>().add(const DealsRetryPressed()),
                ),
              ),
            ),
          SliverList.separated(
            itemCount: rows,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpace.lg),
            itemBuilder: (context, row) {
              final start = row * columns;
              final end = (start + columns).clamp(0, deals.length);
              return _Row(
                columns: columns,
                children: [for (final d in deals.sublist(start, end)) _card(context, d)],
              );
            },
          ),
          SliverToBoxAdapter(child: _LoadMoreFooter(state: state)),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, Deal deal) =>
      DealCard(key: ValueKey(deal.gameID), deal: deal, onTap: () => AppRouter.openDeal(context, deal));
}

/// One row of 1 or 2 cards, top-aligned, each taking an equal share.
class _Row extends StatelessWidget {
  const _Row({required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (columns == 1) return children.first;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < columns; i++) ...[
          if (i > 0) const SizedBox(width: AppSpace.lg),
          Expanded(child: i < children.length ? children[i] : const SizedBox.shrink()),
        ],
      ],
    );
  }
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({required this.state});

  final DealsLoaded state;

  @override
  Widget build(BuildContext context) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.only(top: AppSpace.lg),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.loadMoreFailed) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpace.sm),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text('Couldn’t load more deals.'),
            TextButton(
              onPressed: () => context.read<DealsBloc>().add(const DealsNextPageRequested()),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
