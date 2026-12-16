import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Keys of everything kept in SharedPreferences.
abstract final class StorageKeys {
  static const String isDark = 'settings.isDark';
  static const String defaultStoreId = 'settings.defaultStoreId';
  static const String watchlist = 'watchlist.items';
  static const String dealsCache = 'cache.deals';
  static const String storesCache = 'cache.stores';
}

/// Thin wrapper over SharedPreferences. Objects are stored as JSON strings
/// (toJson → jsonEncode → setString) and read back the other way round.
class LocalStorage {
  LocalStorage(this._prefs);

  final SharedPreferences _prefs;

  bool? getBool(String key) => _prefs.getBool(key);

  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  String? getString(String key) => _prefs.getString(key);

  Future<void> setString(String key, String value) => _prefs.setString(key, value);

  Future<void> remove(String key) => _prefs.remove(key);

  /// Decoded JSON, or null when the key is missing or the text is corrupted.
  /// Never throws: a broken save must not crash the app on start.
  Object? readJson(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null;
    }
  }

  /// [value] must be JSON-encodable (maps, lists, strings, numbers, bools).
  Future<void> writeJson(String key, Object value) => _prefs.setString(key, jsonEncode(value));

  /// Size in bytes of the stored text (shown in Settings → Storage).
  int sizeInBytes(String key) => utf8.encode(_prefs.getString(key) ?? '').length;
}
