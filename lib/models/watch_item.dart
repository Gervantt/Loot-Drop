import 'package:equatable/equatable.dart';

import '../core/network/api_urls.dart';
import '../core/utils/json_parse.dart';
import 'deal.dart';
import 'game_detail.dart';

/// A game saved to the Watchlist. Remembers the price when it was saved so the
/// app can flag "Price dropped" after a refresh.
class WatchItem extends Equatable {
  const WatchItem({
    required this.gameID,
    required this.title,
    required this.priceWhenSaved,
    required this.currentPrice,
    required this.savedAt,
    this.thumb = '',
    this.steamAppID,
    this.bestStoreID,
  });

  factory WatchItem.fromDeal(Deal deal, {DateTime? now}) => WatchItem(
        gameID: deal.gameID,
        title: deal.title,
        thumb: deal.thumb,
        steamAppID: deal.steamAppID,
        priceWhenSaved: deal.salePrice,
        currentPrice: deal.salePrice,
        bestStoreID: deal.storeID,
        savedAt: now ?? DateTime.now(),
      );

  factory WatchItem.fromDetail(GameDetail detail, {DateTime? now}) {
    final best = detail.bestDeal;
    return WatchItem(
      gameID: detail.gameID,
      title: detail.title,
      thumb: detail.thumb,
      steamAppID: detail.steamAppID,
      priceWhenSaved: best?.price ?? 0,
      currentPrice: best?.price ?? 0,
      bestStoreID: best?.storeID,
      savedAt: now ?? DateTime.now(),
    );
  }

  /// Reads what [toJson] wrote. Missing fields fall back to safe defaults.
  factory WatchItem.fromJson(Map<String, dynamic> json) {
    final saved = toDoubleSafe(json['priceWhenSaved']);
    return WatchItem(
      gameID: toStringSafe(json['gameID']),
      title: toStringSafe(json['title'], 'Unknown game'),
      thumb: toStringSafe(json['thumb']),
      steamAppID: toStringOrNull(json['steamAppID']),
      priceWhenSaved: saved,
      // Older saves may lack currentPrice: then "no change" is the honest answer.
      currentPrice: json.containsKey('currentPrice') ? toDoubleSafe(json['currentPrice']) : saved,
      bestStoreID: toStringOrNull(json['bestStoreID']),
      // savedAt is stored as milliseconds (a JSON number).
      savedAt: DateTime.fromMillisecondsSinceEpoch((json['savedAt'] as num?)?.toInt() ?? 0),
    );
  }

  final String gameID;
  final String title;
  final String thumb;
  final String? steamAppID;
  final double priceWhenSaved;
  final double currentPrice;
  final String? bestStoreID;
  final DateTime savedAt;

  /// Half a cent of tolerance so floating point noise never shows as a drop.
  bool get priceDropped => currentPrice < priceWhenSaved - 0.005;

  double get dropAmount => priceDropped ? priceWhenSaved - currentPrice : 0;

  String get imageUrl => ApiUrls.gameImage(steamAppID: steamAppID, thumb: thumb);

  WatchItem copyWith({double? currentPrice, String? bestStoreID}) => WatchItem(
        gameID: gameID,
        title: title,
        thumb: thumb,
        steamAppID: steamAppID,
        priceWhenSaved: priceWhenSaved,
        currentPrice: currentPrice ?? this.currentPrice,
        bestStoreID: bestStoreID ?? this.bestStoreID,
        savedAt: savedAt,
      );

  Map<String, dynamic> toJson() => {
        'gameID': gameID,
        'title': title,
        'thumb': thumb,
        'steamAppID': steamAppID,
        'priceWhenSaved': priceWhenSaved,
        'currentPrice': currentPrice,
        'bestStoreID': bestStoreID,
        'savedAt': savedAt.millisecondsSinceEpoch,
      };

  @override
  List<Object?> get props =>
      [gameID, title, thumb, steamAppID, priceWhenSaved, currentPrice, bestStoreID, savedAt];
}
