import 'dart:async';

import 'package:equatable/equatable.dart';

import '../../models/deal_filters.dart';

/// Everything the Deals screen can ask DealsBloc to do.
sealed class DealsEvent extends Equatable {
  const DealsEvent();

  @override
  List<Object?> get props => const [];
}

/// Screen opened: load the first page.
final class DealsStarted extends DealsEvent {
  const DealsStarted();
}

/// Pull-to-refresh. [completer] finishes when the reload is done, so
/// RefreshIndicator knows when to hide its spinner.
final class DealsRefreshed extends DealsEvent {
  DealsRefreshed({Completer<void>? completer}) : completer = completer ?? Completer<void>();

  final Completer<void> completer;
}

/// The list was scrolled near its end: append the next page.
final class DealsNextPageRequested extends DealsEvent {
  const DealsNextPageRequested();
}

/// Retry button on the error view or the offline banner.
final class DealsRetryPressed extends DealsEvent {
  const DealsRetryPressed();
}

/// Text typed in the search field. Debounced in the bloc (see DealsBloc).
final class DealsQueryChanged extends DealsEvent {
  const DealsQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// A chip was tapped. Carries the COMPLETE new store/price/sort selection;
/// null means "no filter" (All stores / any price).
final class DealsFilterChanged extends DealsEvent {
  const DealsFilterChanged({this.storeId, this.maxPrice, this.sort = DealSort.bestDeal});

  final String? storeId;
  final double? maxPrice;
  final DealSort sort;

  @override
  List<Object?> get props => [storeId, maxPrice, sort];
}

/// "Clear search & filters" on the empty view. Keeps the sort order.
final class DealsFiltersReset extends DealsEvent {
  const DealsFiltersReset();
}
