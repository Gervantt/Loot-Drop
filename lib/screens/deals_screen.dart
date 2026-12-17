import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/deals/deals_bloc.dart';
import '../core/theme/app_tokens.dart';
import '../models/deal_filters.dart';
import '../widgets/deals_list_sliver.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/fill_remaining_sliver.dart';
import '../widgets/filter_chips.dart';
import '../widgets/search_field.dart';

/// Tab 1: the deal feed. Header, then one of the DealsBloc states.
class DealsScreen extends StatefulWidget {
  const DealsScreen({super.key});

  @override
  State<DealsScreen> createState() => _DealsScreenState();
}

class _DealsScreenState extends State<DealsScreen> {
  /// Start loading the next page this many pixels before the end.
  static const double _loadMoreThreshold = 600;

  /// Owned by the screen (UI state); the bloc only receives the text.
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  // Callbacks → context.read. Typing fires an event per keystroke; the
  // bloc's debounce transformer turns that into one request.
  void _onQueryChanged(String text) => context.read<DealsBloc>().add(DealsQueryChanged(text));

  void _clearSearch() {
    _search.clear();
    context.read<DealsBloc>().add(const DealsQueryChanged(''));
  }

  void _resetAll() {
    _search.clear();
    context.read<DealsBloc>().add(const DealsFiltersReset());
  }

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
                    padding: EdgeInsets.fromLTRB(margin, AppSpace.sm, margin, AppSpace.sm),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _DealsHeader(),
                          const SizedBox(height: AppSpace.sm),
                          SearchField(
                            controller: _search,
                            onChanged: _onQueryChanged,
                            onCleared: _clearSearch,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: DealFilterChips(margin: margin)),
                  BlocBuilder<DealsBloc, DealsState>(
                    builder: (context, state) => switch (state) {
                      DealsLoading() => SkeletonListSliver(margin: margin, columns: columns),
                      DealsLoaded() => DealsListSliver(state: state, margin: margin, columns: columns),
                      DealsError(:final message) => FillRemainingSliver(
                        child: ErrorView(
                          message: message,
                          onRetry: () => context.read<DealsBloc>().add(const DealsRetryPressed()),
                        ),
                      ),
                      DealsEmpty(:final filters) => FillRemainingSliver(
                        child: EmptyView(
                          icon: Icons.search_off,
                          title: 'No deals found',
                          message: TextSpan(text: _emptyMessage(filters)),
                          actionLabel: filters.isNarrowed ? 'Clear search & filters' : null,
                          onAction: _resetAll,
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

/// "Nothing matches “halo” under $5. Try a shorter name or loosen the filters."
String _emptyMessage(DealFilters filters) {
  if (!filters.isNarrowed) return 'No deals right now. Pull down to refresh.';
  final query = filters.query.isEmpty ? 'these filters' : '“${filters.query}”';
  final price = filters.maxPrice == null ? '' : ' under \$${filters.maxPrice!.toStringAsFixed(0)}';
  return 'Nothing matches $query$price. Try a shorter name or loosen the filters.';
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
