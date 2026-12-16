import 'package:equatable/equatable.dart';

import '../core/network/api_urls.dart';
import '../core/utils/json_parse.dart';

/// One row of GET /deals. Immutable: all fields are final, changes go through
/// copyWith. Equatable compares by [props], so two Deals with the same data
/// are equal and Bloc can skip emitting a state that didn't change.
class Deal extends Equatable {
  const Deal({
    required this.dealID,
    required this.gameID,
    required this.title,
    required this.storeID,
    required this.salePrice,
    required this.normalPrice,
    required this.savings,
    this.metacriticScore = 0,
    this.steamRatingText,
    this.steamAppID,
    this.thumb = '',
    this.releaseDate,
    this.lastChange,
    this.dealRating = 0,
  });

  /// Never throws on missing / null / string-typed numbers: see json_parse.dart.
  factory Deal.fromJson(Map<String, dynamic> json) {
    return Deal(
      dealID: toStringSafe(json['dealID']),
      gameID: toStringSafe(json['gameID']),
      title: toStringSafe(json['title'], 'Unknown game'),
      storeID: toStringSafe(json['storeID']),
      // Prices arrive as strings ("9.99"); toDoubleSafe also accepts numbers.
      salePrice: toDoubleSafe(json['salePrice']),
      normalPrice: toDoubleSafe(json['normalPrice']),
      savings: toDoubleSafe(json['savings']),
      metacriticScore: toIntSafe(json['metacriticScore']),
      steamRatingText: toStringOrNull(json['steamRatingText']),
      steamAppID: toStringOrNull(json['steamAppID']),
      thumb: toStringSafe(json['thumb']),
      // releaseDate / lastChange are real JSON numbers (unix seconds).
      // `as num?` accepts int AND double (both are subtypes of num), so it
      // doesn't crash when the server sends 1706832000 (an int) where a plain
      // `as double` would throw. `.toInt()` normalises; `?.` keeps null as null.
      releaseDate: (json['releaseDate'] as num?)?.toInt(),
      lastChange: (json['lastChange'] as num?)?.toInt(),
      dealRating: toDoubleSafe(json['dealRating']),
    );
  }

  final String dealID;
  final String gameID;
  final String title;
  final String storeID;
  final double salePrice;
  final double normalPrice;

  /// Discount in percent, e.g. 74.98.
  final double savings;

  /// 0 means "no score" (the UI hides the MC chip).
  final int metacriticScore;
  final String? steamRatingText;
  final String? steamAppID;
  final String thumb;
  final int? releaseDate;
  final int? lastChange;
  final double dealRating;

  /// Rounded discount for the "−75%" tag.
  int get savingsPercent => savings.round();

  /// How much cheaper than the normal price, never negative.
  double get savedAmount => normalPrice > salePrice ? normalPrice - salePrice : 0;

  /// Steam header when available, otherwise CheapShark's thumb.
  String get imageUrl => ApiUrls.gameImage(steamAppID: steamAppID, thumb: thumb);

  Map<String, dynamic> toJson() => {
        'dealID': dealID,
        'gameID': gameID,
        'title': title,
        'storeID': storeID,
        'salePrice': salePrice,
        'normalPrice': normalPrice,
        'savings': savings,
        'metacriticScore': metacriticScore,
        'steamRatingText': steamRatingText,
        'steamAppID': steamAppID,
        'thumb': thumb,
        'releaseDate': releaseDate,
        'lastChange': lastChange,
        'dealRating': dealRating,
      };

  Deal copyWith({double? salePrice, double? normalPrice, double? savings, String? storeID}) {
    return Deal(
      dealID: dealID,
      gameID: gameID,
      title: title,
      storeID: storeID ?? this.storeID,
      salePrice: salePrice ?? this.salePrice,
      normalPrice: normalPrice ?? this.normalPrice,
      savings: savings ?? this.savings,
      metacriticScore: metacriticScore,
      steamRatingText: steamRatingText,
      steamAppID: steamAppID,
      thumb: thumb,
      releaseDate: releaseDate,
      lastChange: lastChange,
      dealRating: dealRating,
    );
  }

  @override
  List<Object?> get props => [
        dealID,
        gameID,
        title,
        storeID,
        salePrice,
        normalPrice,
        savings,
        metacriticScore,
        steamRatingText,
        steamAppID,
        thumb,
        releaseDate,
        lastChange,
        dealRating,
      ];
}
