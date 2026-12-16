import 'package:equatable/equatable.dart';

/// Named routes of the app.
abstract final class AppRoutes {
  static const String home = '/';
  static const String gameDetail = '/game';
}

/// What the detail screen needs to open. Only [gameID] is required (deep links
/// know nothing else); the rest comes from the card for an instant header.
class GameDetailArgs extends Equatable {
  const GameDetailArgs({
    required this.gameID,
    this.title,
    this.imageUrl,
    this.fallbackImageUrl,
    this.steamRatingText,
    this.metacriticScore = 0,
  });

  final String gameID;
  final String? title;
  final String? imageUrl;
  final String? fallbackImageUrl;
  final String? steamRatingText;
  final int metacriticScore;

  @override
  List<Object?> get props => [gameID, title, imageUrl, fallbackImageUrl, steamRatingText, metacriticScore];
}
