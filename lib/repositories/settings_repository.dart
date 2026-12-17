import '../services/local_storage.dart';

/// User preferences stored on the device.
class SettingsRepository {
  SettingsRepository(this._storage);

  final LocalStorage _storage;

  /// null until the user has chosen once (then main.dart follows the system).
  bool? get savedIsDark => _storage.getBool(StorageKeys.isDark);

  Future<void> saveIsDark(bool isDark) => _storage.setBool(StorageKeys.isDark, isDark);
}
