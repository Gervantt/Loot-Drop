import 'package:equatable/equatable.dart';

import '../../models/game_detail.dart';

/// The detail screen is loading, has data, or failed.
sealed class GameDetailState extends Equatable {
  const GameDetailState();

  @override
  List<Object?> get props => const [];
}

final class GameDetailLoading extends GameDetailState {
  const GameDetailLoading();
}

final class GameDetailLoaded extends GameDetailState {
  const GameDetailLoaded(this.detail);

  final GameDetail detail;

  @override
  List<Object?> get props => [detail];
}

final class GameDetailError extends GameDetailState {
  const GameDetailError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
