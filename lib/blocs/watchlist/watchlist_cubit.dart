import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/network/api_exception.dart';
import '../../models/game_detail.dart';
import '../../models/watch_item.dart';
import '../../repositories/deals_repository.dart';
import '../../repositories/watchlist_repository.dart';
import 'watchlist_state.dart';

export 'watchlist_state.dart';

/// The Watchlist. Every change emits a NEW state (lists are rebuilt, never
/// mutated) and is then written to disk through [WatchlistRepository].
class WatchlistCubit extends Cubit<WatchlistState> {
  WatchlistCubit(this._repository, this._deals, {List<WatchItem> initialItems = const []})
    : super(WatchlistState(items: initialItems));

  final WatchlistRepository _repository;
  final DealsRepository _deals;

  Future<void> add(WatchItem item) async {
    if (state.contains(item.gameID)) return;
    // UI: heart fills, FAB says "In Watchlist", badge +1, SnackBar with Undo.
    await _emitAndSave(
      WatchlistState(
        items: [item, ...state.items],
        lastChange: WatchlistChange(WatchlistAction.added, item, 0),
      ),
    );
  }

  Future<void> remove(String gameID) async {
    final index = state.items.indexWhere((item) => item.gameID == gameID);
    if (index == -1) return;
    // UI: row disappears, heart empties, badge −1, "Removed" SnackBar with Undo.
    await _emitAndSave(
      WatchlistState(
        items: [...state.items.take(index), ...state.items.skip(index + 1)],
        lastChange: WatchlistChange(WatchlistAction.removed, state.items[index], index),
      ),
    );
  }

  /// Heart button and detail FAB: add when missing, remove when saved.
  Future<void> toggle(WatchItem item) => state.contains(item.gameID) ? remove(item.gameID) : add(item);

  /// Reverts [WatchlistState.lastChange] (SnackBar "Undo").
  Future<void> undo() async {
    final change = state.lastChange;
    if (change == null) return;
    final items = switch (change.action) {
      WatchlistAction.added => [
        for (final item in state.items)
          if (item.gameID != change.item.gameID) item,
      ],
      WatchlistAction.removed => [
        ...state.items.take(change.index),
        change.item,
        ...state.items.skip(change.index),
      ],
    };
    // UI: the list and badge go back to how they were; no new SnackBar.
    await _emitAndSave(WatchlistState(items: items));
  }

  /// Fetches today's best price of every saved game in one request and marks
  /// the ones that dropped. Failures are silent: old prices stay.
  Future<void> refreshPrices() async {
    if (state.items.isEmpty) return;
    try {
      final games = await _deals.fetchGames([for (final item in state.items) item.gameID]);
      if (isClosed || games.isEmpty) return;
      // UI: prices update, "Price dropped −$5.00" chips appear.
      await _emitAndSave(
        WatchlistState(
          items: [for (final item in state.items) _withLatestPrice(item, games[item.gameID])],
          lastChange: state.lastChange,
        ),
      );
    } on ApiException {
      // Offline: keep showing the saved prices.
    }
  }

  /// Called when a detail screen loads, so a saved game gets its fresh price.
  Future<void> updateFromDetail(GameDetail detail) async {
    if (!state.contains(detail.gameID)) return;
    final items = [
      for (final item in state.items) item.gameID == detail.gameID ? _withLatestPrice(item, detail) : item,
    ];
    // UI: the Watchlist row shows the new price / "Price dropped".
    await _emitAndSave(WatchlistState(items: items, lastChange: state.lastChange));
  }

  static WatchItem _withLatestPrice(WatchItem item, GameDetail? detail) {
    final best = detail?.bestDeal;
    if (best == null) return item;
    return item.copyWith(currentPrice: best.price, bestStoreID: best.storeID);
  }

  Future<void> _emitAndSave(WatchlistState next) async {
    if (next == state) return;
    emit(next);
    await _repository.save(next.items);
  }
}
