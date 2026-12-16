import 'package:equatable/equatable.dart';

import '../core/network/api_urls.dart';
import '../core/utils/json_parse.dart';
import 'store_price.dart';

/// GET /games?id={gameID}: info, cheapestPriceEver and every store's offer.
class GameDetail extends Equatable {
  const GameDetail({
    required this.gameID,
    required this.title,
    required this.thumb,
    required this.cheapestPriceEver,
    required this.deals,
    this.steamAppID,
    this.cheapestPriceDate,
  });

  /// The response has no gameID field, so the caller passes the one it asked for.
  factory GameDetail.fromJson(Map<String, dynamic> json, {required String gameID}) {
    final info = toMapSafe(json['info']);
    final cheapest = toMapSafe(json['cheapestPriceEver']);
    // `date` is unix seconds as a JSON number; `as num?` takes int or double.
    final seconds = (cheapest['date'] as num?)?.toInt();
    // Build a NEW sorted list (cheapest first); the parsed list isn't shared.
    final deals = toObjectListSafe(json['deals']).map(StorePrice.fromJson).toList()
      ..sort((a, b) => a.price.compareTo(b.price));

    return GameDetail(
      gameID: gameID,
      title: toStringSafe(info['title'], 'Unknown game'),
      steamAppID: toStringOrNull(info['steamAppID']),
      thumb: toStringSafe(info['thumb']),
      cheapestPriceEver: toDoubleSafe(cheapest['price']),
      cheapestPriceDate: seconds == null ? null : DateTime.fromMillisecondsSinceEpoch(seconds * 1000),
      deals: List.unmodifiable(deals),
    );
  }

  final String gameID;
  final String title;
  final String? steamAppID;
  final String thumb;
  final double cheapestPriceEver;
  final DateTime? cheapestPriceDate;

  /// Store offers sorted by price, cheapest first.
  final List<StorePrice> deals;

  StorePrice? get bestDeal => deals.isEmpty ? null : deals.first;

  String get imageUrl => ApiUrls.gameImage(steamAppID: steamAppID, thumb: thumb);

  @override
  List<Object?> get props => [gameID, title, steamAppID, thumb, cheapestPriceEver, cheapestPriceDate, deals];
}
