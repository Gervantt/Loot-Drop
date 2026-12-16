import 'package:equatable/equatable.dart';

import '../core/network/api_urls.dart';
import '../core/utils/json_parse.dart';

/// GET /stores → one store (Steam, GOG, Epic…).
class Store extends Equatable {
  const Store({
    required this.storeID,
    required this.storeName,
    this.isActive = true,
    this.logoUrl = '',
    this.iconUrl = '',
  });

  factory Store.fromJson(Map<String, dynamic> json) {
    final images = toMapSafe(json['images']);
    return Store(
      storeID: toStringSafe(json['storeID']),
      storeName: toStringSafe(json['storeName'], 'Store'),
      // isActive is a JSON number (1 / 0). `as num?` accepts int or double.
      isActive: (json['isActive'] as num?)?.toInt() == 1,
      // Image paths are relative ("/img/stores/logos/0.png"): prefix the site.
      logoUrl: ApiUrls.storeAsset(toStringSafe(images['logo'])),
      iconUrl: ApiUrls.storeAsset(toStringSafe(images['icon'])),
    );
  }

  final String storeID;
  final String storeName;
  final bool isActive;
  final String logoUrl;
  final String iconUrl;

  /// First letter for the fallback tile when the logo can't load.
  String get initial => storeName.isEmpty ? '?' : storeName[0].toUpperCase();

  /// Stored back in the same shape the API uses, so fromJson reads both.
  Map<String, dynamic> toJson() => {
        'storeID': storeID,
        'storeName': storeName,
        'isActive': isActive ? 1 : 0,
        'images': {
          'logo': logoUrl.replaceFirst(ApiUrls.site, ''),
          'icon': iconUrl.replaceFirst(ApiUrls.site, ''),
        },
      };

  @override
  List<Object?> get props => [storeID, storeName, isActive, logoUrl, iconUrl];
}
