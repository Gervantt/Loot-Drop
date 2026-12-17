import '../models/watch_item.dart';
import '../services/local_storage.dart';

/// Saves and loads the Watchlist on the device.
/// Format: `List<WatchItem>` → toJson → jsonEncode → one SharedPreferences string.
class WatchlistRepository {
  WatchlistRepository(this._storage);

  final LocalStorage _storage;

  /// Synchronous on purpose: SharedPreferences is already in memory after
  /// getInstance(), so main.dart can read it before runApp.
  /// Missing or corrupted data gives an empty list, never a crash.
  List<WatchItem> load() {
    final json = _storage.readJson(StorageKeys.watchlist);
    if (json is! List) return const [];
    return json
        .whereType<Map<String, dynamic>>()
        .map(WatchItem.fromJson)
        .where((item) => item.gameID.isNotEmpty)
        .toList();
  }

  Future<void> save(List<WatchItem> items) =>
      _storage.writeJson(StorageKeys.watchlist, items.map((item) => item.toJson()).toList());
}
