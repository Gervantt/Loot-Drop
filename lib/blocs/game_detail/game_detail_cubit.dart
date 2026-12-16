import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/network/api_exception.dart';
import '../../repositories/deals_repository.dart';
import 'game_detail_state.dart';

export 'game_detail_state.dart';

/// Loads one game's prices. One cubit per opened detail screen.
class GameDetailCubit extends Cubit<GameDetailState> {
  GameDetailCubit(this._repository, this.gameID) : super(const GameDetailLoading());

  final DealsRepository _repository;
  final String gameID;

  Future<void> load() async {
    // UI: spinner under the header image.
    emit(const GameDetailLoading());
    try {
      final detail = await _repository.fetchGame(gameID);
      // The user may have left the screen while we waited.
      if (isClosed) return;
      // UI: title, cheapest-ever block, store prices, Watchlist button.
      emit(GameDetailLoaded(detail));
    } on ApiException catch (error) {
      if (isClosed) return;
      // UI: ErrorView with a Retry button that calls retry().
      emit(GameDetailError(error.message));
    }
  }

  Future<void> retry() => load();
}
