import 'package:equatable/equatable.dart';

import '../core/network/api_exception.dart';
import '../models/deal.dart';
import '../models/deal_filters.dart';
import '../models/game_detail.dart';
import '../models/store.dart';
import '../services/cheapshark_api.dart';
import '../services/image_loader.dart';
import '../services/local_storage.dart';

/// Deals saved for offline use, with the time they were downloaded.
class CachedDeals extends Equatable {
  const CachedDeals({required this.deals, required this.savedAt});

  final List<Deal> deals;
  final DateTime savedAt;

  @override
  List<Object?> get props => [deals, savedAt];
}

/// Single source of deal data for the blocs: network via [CheapSharkApi],
/// offline copies via [LocalStorage]. Blocs never see http or SharedPreferences.
class DealsRepository {
  DealsRepository({
    required this.api,
    required this.storage,
    this.images = const ImageLoader(),
    this.clock = DateTime.now,
  });

  final CheapSharkApi api;
  final LocalStorage storage;
  final ImageLoader images;

  /// Injected so tests get a fixed "saved at" time.
  final DateTime Function() clock;

  int get pageSize => CheapSharkApi.pageSize;

  /// One page of deals. A successful, non-empty first page is also saved as
  /// the offline cache. Throws [ApiException] on failure.
  Future<List<Deal>> fetchDeals(DealFilters filters, {int page = 0}) async {
    final deals = await api.fetchDeals(filters: filters, page: page);
    if (page == 0 && deals.isNotEmpty) await _saveDealsCache(deals);
    return deals;
  }

  /// The last saved first page, or null when there is none / it is corrupted.
  CachedDeals? readCachedDeals() {
    final json = storage.readJson(StorageKeys.dealsCache);
    if (json is! Map<String, dynamic>) return null;
    final list = json['deals'];
    final savedAt = json['savedAt'];
    if (list is! List || savedAt is! int) return null;
    return CachedDeals(
      deals: list.whereType<Map<String, dynamic>>().map(Deal.fromJson).toList(),
      savedAt: DateTime.fromMillisecondsSinceEpoch(savedAt),
    );
  }

  Future<void> _saveDealsCache(List<Deal> deals) => storage.writeJson(StorageKeys.dealsCache, {
    'savedAt': clock().millisecondsSinceEpoch,
    'deals': deals.map((d) => d.toJson()).toList(),
  });

  /// Detail screen data. Throws [ApiException] on failure.
  Future<GameDetail> fetchGame(String gameID) => api.fetchGame(gameID);

  /// Current prices for many games at once (Watchlist refresh).
  Future<Map<String, GameDetail>> fetchGames(List<String> gameIDs) => api.fetchGames(gameIDs);

  /// Store list from the network, saved for offline use. Falls back to the
  /// saved copy when the network fails; rethrows only when there is none.
  Future<List<Store>> fetchStores() async {
    try {
      final stores = await api.fetchStores();
      await storage.writeJson(StorageKeys.storesCache, stores.map((s) => s.toJson()).toList());
      return stores;
    } on ApiException {
      final cached = storage.readJson(StorageKeys.storesCache);
      if (cached is List && cached.isNotEmpty) {
        return cached.whereType<Map<String, dynamic>>().map(Store.fromJson).toList();
      }
      rethrow;
    }
  }

  /// Bytes of saved deal data (shown in Settings).
  int get cacheSizeBytes =>
      storage.sizeInBytes(StorageKeys.dealsCache) + storage.sizeInBytes(StorageKeys.storesCache);

  /// Removes saved deals, stores and images. The Watchlist is not touched.
  Future<void> clearCache() async {
    await storage.remove(StorageKeys.dealsCache);
    await storage.remove(StorageKeys.storesCache);
    await images.clear();
  }
}
