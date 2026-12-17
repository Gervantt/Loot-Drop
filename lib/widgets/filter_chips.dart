import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/deals/deals_bloc.dart';
import '../blocs/stores/stores_cubit.dart';
import '../core/theme/app_tokens.dart';
import '../models/deal_filters.dart';
import '../models/store.dart';

/// Two horizontally scrolling chip rows: stores, then sort + max price.
class DealFilterChips extends StatelessWidget {
  const DealFilterChips({super.key, required this.margin});

  /// Horizontal screen margin, used as the rows' scroll padding.
  final double margin;

  static const List<double> priceSteps = [5, 10, 15];

  @override
  Widget build(BuildContext context) {
    // In build → BlocSelector: only rebuilds when the filters change,
    // not on every page of deals that arrives.
    return BlocSelector<DealsBloc, DealsState, DealFilters>(
      selector: (state) => state.filters,
      builder: (context, filters) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BlocSelector<StoresCubit, StoresState, List<Store>>(
            selector: (state) => state.chipStores,
            builder: (context, stores) => _ChipRow(
              margin: margin,
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: filters.storeId == null,
                  onSelected: (_) => _selectStore(context, filters, null),
                ),
                for (final store in stores)
                  FilterChip(
                    label: Text(store.storeName),
                    selected: filters.storeId == store.storeID,
                    onSelected: (selected) => _selectStore(context, filters, selected ? store.storeID : null),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xs),
          _ChipRow(
            margin: margin,
            children: [
              _SortChip(filters: filters),
              for (final price in priceSteps)
                FilterChip(
                  label: Text('Under \$${price.toStringAsFixed(0)}'),
                  selected: filters.maxPrice == price,
                  // Tapping the selected price again clears it.
                  onSelected: (selected) => _selectPrice(context, filters, selected ? price : null),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // Chip callbacks → context.read. Each event carries the full selection:
  // the tapped value changes, the other filters are copied from [current].

  static void _selectStore(BuildContext context, DealFilters current, String? storeId) {
    context.read<DealsBloc>().add(
      DealsFilterChanged(storeId: storeId, maxPrice: current.maxPrice, sort: current.sort),
    );
  }

  static void _selectPrice(BuildContext context, DealFilters current, double? maxPrice) {
    context.read<DealsBloc>().add(
      DealsFilterChanged(storeId: current.storeId, maxPrice: maxPrice, sort: current.sort),
    );
  }
}

class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.margin, required this.children});

  final double margin;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // A Row in a horizontal scroll view: chips size to their text, so a big
    // text scale makes them taller instead of overflowing.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: margin),
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpace.sm),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// "Best deal ▾" chip that opens the sort menu.
class _SortChip extends StatelessWidget {
  const _SortChip({required this.filters});

  final DealFilters filters;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PopupMenuButton<DealSort>(
      tooltip: 'Sort deals',
      initialValue: filters.sort,
      onSelected: (sort) => context.read<DealsBloc>().add(
        DealsFilterChanged(storeId: filters.storeId, maxPrice: filters.maxPrice, sort: sort),
      ),
      itemBuilder: (_) => [
        for (final sort in DealSort.values) PopupMenuItem(value: sort, child: Text(sort.label)),
      ],
      child: Chip(
        backgroundColor: scheme.surfaceContainerHigh,
        side: BorderSide.none,
        avatar: Icon(Icons.sort, size: 18, color: scheme.onSurface),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(filters.sort.label),
            const SizedBox(width: 2),
            Icon(Icons.expand_more, size: 18, color: scheme.onSurface),
          ],
        ),
      ),
    );
  }
}
