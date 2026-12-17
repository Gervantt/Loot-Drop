import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stream_transform/stream_transform.dart';

import '../../core/network/api_exception.dart';
import '../../models/deal.dart';
import '../../models/deal_filters.dart';
import '../../repositories/deals_repository.dart';
import 'deals_event.dart';
import 'deals_state.dart';

export 'deals_event.dart';
export 'deals_state.dart';

/// Real-time search transformer:
/// 1. `debounce`: wait until typing pauses for [duration] → one request for
///    "halo" instead of four for "h", "ha", "hal", "halo".
/// 2. `restartable`: if a newer query arrives while the previous request is
///    still running, that handler is cancelled and its result never emitted.
EventTransformer<E> debounceRestartable<E>(Duration duration) {
  return (events, mapper) => restartable<E>().call(events.debounce(duration), mapper);
}

/// Feed logic: events in, states out. Talks only to [DealsRepository].
class DealsBloc extends Bloc<DealsEvent, DealsState> {
  DealsBloc(
    this._repository, {
    DealFilters initialFilters = const DealFilters(),
    Duration searchDebounce = const Duration(milliseconds: 400),
    this.clock = DateTime.now,
  }) : super(DealsLoading(filters: initialFilters)) {
    on<DealsStarted>((event, emit) => _loadFirstPage(emit, state.filters, showLoading: true));
    on<DealsRetryPressed>((event, emit) => _loadFirstPage(emit, state.filters, showLoading: true));
    on<DealsRefreshed>(_onRefreshed);
    // droppable(): while a page is loading, extra scroll events are ignored.
    on<DealsNextPageRequested>(_onNextPageRequested, transformer: droppable());
    on<DealsQueryChanged>(_onQueryChanged, transformer: debounceRestartable(searchDebounce));
    // restartable(): tapping chips quickly only keeps the last request.
    on<DealsFilterChanged>(_onFilterChanged, transformer: restartable());
    on<DealsFiltersReset>(
      (event, emit) => _loadFirstPage(emit, DealFilters(sort: state.filters.sort), showLoading: true),
    );
  }

  final DealsRepository _repository;

  /// Injected so tests get a fixed "updated at" time.
  final DateTime Function() clock;

  /// Grows with every first-page request. A response whose id is no longer
  /// the latest is dropped, so an old slow request can't overwrite new results.
  int _requestId = 0;

  Future<void> _onQueryChanged(DealsQueryChanged event, Emitter<DealsState> emit) async {
    final query = event.query.trim();
    if (query == state.filters.query) return; // e.g. only spaces were added
    await _loadFirstPage(emit, state.filters.withQuery(query), showLoading: true);
  }

  Future<void> _onFilterChanged(DealsFilterChanged event, Emitter<DealsState> emit) async {
    final filters = DealFilters(
      storeId: event.storeId,
      maxPrice: event.maxPrice,
      sort: event.sort,
      query: state.filters.query,
    );
    if (filters == state.filters) return;
    await _loadFirstPage(emit, filters, showLoading: true);
  }

  Future<void> _onRefreshed(DealsRefreshed event, Emitter<DealsState> emit) async {
    try {
      // No Loading state: the current list stays visible under the spinner.
      await _loadFirstPage(emit, state.filters, showLoading: false);
    } finally {
      event.completer.complete(); // RefreshIndicator hides its spinner.
    }
  }

  /// Loads page 0 for [filters]. On failure falls back to the offline cache.
  Future<void> _loadFirstPage(
    Emitter<DealsState> emit,
    DealFilters filters, {
    required bool showLoading,
  }) async {
    final requestId = ++_requestId;
    // UI: skeleton cards under the header, chips stay usable.
    if (showLoading) emit(DealsLoading(filters: filters));

    try {
      final deals = await _repository.fetchDeals(filters);
      if (requestId != _requestId) return;
      if (deals.isEmpty) {
        // UI: "No deals found" + "Clear search & filters" button.
        emit(DealsEmpty(filters: filters));
        return;
      }
      // UI: the list of deal cards, infinite scroll enabled when hasMore.
      emit(
        DealsLoaded(
          filters: filters,
          deals: _mergeUnique(const [], deals),
          hasMore: deals.length >= _repository.pageSize,
          updatedAt: clock(),
        ),
      );
    } on ApiException catch (error) {
      if (requestId != _requestId) return;
      final cached = _repository.readCachedDeals();
      if (cached != null && cached.deals.isNotEmpty) {
        // UI: saved list + "Offline: showing saved deals" banner with Retry.
        emit(
          DealsLoaded(
            filters: filters,
            deals: _mergeUnique(const [], cached.deals),
            hasMore: false,
            isOffline: true,
            updatedAt: cached.savedAt,
          ),
        );
      } else {
        // UI: ErrorView ("No connection") with a Retry button.
        emit(DealsError(filters: filters, message: error.message));
      }
    }
  }

  Future<void> _onNextPageRequested(DealsNextPageRequested event, Emitter<DealsState> emit) async {
    final current = state;
    if (current is! DealsLoaded || !current.hasMore || current.isOffline || current.isLoadingMore) {
      return;
    }
    final requestId = _requestId;
    // UI: small spinner under the last card.
    emit(current.copyWith(isLoadingMore: true, loadMoreFailed: false));

    try {
      final nextPage = current.page + 1;
      final deals = await _repository.fetchDeals(current.filters, page: nextPage);
      if (requestId != _requestId) return; // filters changed meanwhile
      // UI: the list grows; a NEW list is built, the old one isn't mutated.
      emit(
        current.copyWith(
          deals: _mergeUnique(current.deals, deals),
          page: nextPage,
          hasMore: deals.length >= _repository.pageSize,
          isLoadingMore: false,
        ),
      );
    } on ApiException {
      if (requestId != _requestId) return;
      // UI: "Couldn't load more" + Retry under the list; loaded deals stay.
      emit(current.copyWith(isLoadingMore: false, loadMoreFailed: true));
    }
  }

  /// Returns a NEW list: [current] followed by the games of [page] that are not
  /// shown yet. Each game appears once, so the Hero tag `deal-image-$gameID`
  /// stays unique on screen.
  static List<Deal> _mergeUnique(List<Deal> current, List<Deal> page) {
    final seen = {for (final deal in current) deal.gameID};
    return [...current, ...page.where((deal) => seen.add(deal.gameID))];
  }
}
