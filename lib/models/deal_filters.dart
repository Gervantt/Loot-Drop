import 'package:equatable/equatable.dart';

/// Sort options of the feed and the CheapShark `sortBy` value for each.
enum DealSort {
  bestDeal('Deal Rating', 'Best deal'),
  biggestDiscount('Savings', 'Biggest %'),
  lowestPrice('Price', 'Lowest price'),
  newest('Recent', 'Newest');

  const DealSort(this.apiValue, this.label);

  final String apiValue;
  final String label;
}

/// Everything that shapes the deals request: store, max price, sort, search.
/// Immutable + Equatable, so "same filters" can be detected with ==.
class DealFilters extends Equatable {
  const DealFilters({this.storeId, this.maxPrice, this.sort = DealSort.bestDeal, this.query = ''});

  /// null = all stores.
  final String? storeId;

  /// null = any price.
  final double? maxPrice;
  final DealSort sort;

  /// Search text, already trimmed. Empty = no search.
  final String query;

  /// True when something narrows the results (used by the empty state).
  bool get isNarrowed => storeId != null || maxPrice != null || query.isNotEmpty;

  DealFilters withQuery(String query) =>
      DealFilters(storeId: storeId, maxPrice: maxPrice, sort: sort, query: query);

  @override
  List<Object?> get props => [storeId, maxPrice, sort, query];
}
