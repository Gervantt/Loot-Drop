import 'package:equatable/equatable.dart';

import '../../models/deal.dart';
import '../../models/deal_filters.dart';

/// The Deals screen is always in exactly one of these states. `sealed` lets the
/// UI `switch` over them and the compiler checks that every case is handled.
/// Every state carries [filters] so the search field and chips stay correct
/// while loading or after an error.
sealed class DealsState extends Equatable {
  const DealsState({required this.filters});

  final DealFilters filters;

  @override
  List<Object?> get props => [filters];
}

/// First load, nothing to show yet → skeleton cards.
final class DealsLoading extends DealsState {
  const DealsLoading({required super.filters});
}

/// Deals to show. Immutable: changes create a new state through [copyWith].
final class DealsLoaded extends DealsState {
  const DealsLoaded({
    required super.filters,
    required this.deals,
    required this.hasMore,
    this.page = 0,
    this.isOffline = false,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
    this.updatedAt,
  });

  final List<Deal> deals;

  /// Another page probably exists (the last page was full).
  final bool hasMore;

  /// Index of the last loaded page.
  final int page;

  /// Showing the saved copy because the network failed → offline banner.
  final bool isOffline;

  /// Next page is on its way → spinner under the list.
  final bool isLoadingMore;

  /// Next page failed → "Couldn't load more" + Retry under the list.
  final bool loadMoreFailed;

  /// When this data was downloaded (shown in the offline banner).
  final DateTime? updatedAt;

  DealsLoaded copyWith({
    List<Deal>? deals,
    bool? hasMore,
    int? page,
    bool? isLoadingMore,
    bool? loadMoreFailed,
  }) {
    return DealsLoaded(
      filters: filters,
      deals: deals ?? this.deals,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
      isOffline: isOffline,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
      updatedAt: updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    filters,
    deals,
    hasMore,
    page,
    isOffline,
    isLoadingMore,
    loadMoreFailed,
    updatedAt,
  ];
}

/// Request failed and there is no saved copy → ErrorView with Retry.
final class DealsError extends DealsState {
  const DealsError({required super.filters, required this.message});

  final String message;

  @override
  List<Object?> get props => [filters, message];
}

/// The request worked but nothing matches → EmptyView.
final class DealsEmpty extends DealsState {
  const DealsEmpty({required super.filters});
}
