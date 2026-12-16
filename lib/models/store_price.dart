import 'package:equatable/equatable.dart';

import '../core/network/api_urls.dart';
import '../core/utils/json_parse.dart';

/// One store's offer inside GET /games?id= → deals[].
class StorePrice extends Equatable {
  const StorePrice({
    required this.storeID,
    required this.dealID,
    required this.price,
    required this.retailPrice,
    required this.savings,
  });

  factory StorePrice.fromJson(Map<String, dynamic> json) {
    return StorePrice(
      storeID: toStringSafe(json['storeID']),
      dealID: toStringSafe(json['dealID']),
      price: toDoubleSafe(json['price']),
      retailPrice: toDoubleSafe(json['retailPrice']),
      savings: toDoubleSafe(json['savings']),
    );
  }

  final String storeID;
  final String dealID;
  final double price;
  final double retailPrice;
  final double savings;

  int get savingsPercent => savings.round();

  /// CheapShark redirect that opens this offer on the store's site.
  String get redirectUrl => ApiUrls.redirect(dealID);

  Map<String, dynamic> toJson() => {
        'storeID': storeID,
        'dealID': dealID,
        'price': price,
        'retailPrice': retailPrice,
        'savings': savings,
      };

  StorePrice copyWith({double? price}) => StorePrice(
        storeID: storeID,
        dealID: dealID,
        price: price ?? this.price,
        retailPrice: retailPrice,
        savings: savings,
      );

  @override
  List<Object?> get props => [storeID, dealID, price, retailPrice, savings];
}
