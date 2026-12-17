import '../core/utils/validators.dart';
import '../services/local_storage.dart';
import '../services/secure_storage.dart';

/// User preferences. Ordinary settings live in SharedPreferences; the alert
/// email is personal data, so it goes to [SecureStorage] instead.
class SettingsRepository {
  SettingsRepository(this._storage, this._secure);

  final LocalStorage _storage;
  final SecureStorage _secure;

  /// null until the user has chosen once (then main.dart follows the system).
  bool? get savedIsDark => _storage.getBool(StorageKeys.isDark);

  Future<void> saveIsDark(bool isDark) => _storage.setBool(StorageKeys.isDark, isDark);

  /// Store chip selected when the app starts; null = All stores.
  String? get defaultStoreId => _storage.getString(StorageKeys.defaultStoreId);

  Future<void> saveDefaultStoreId(String? storeId) => storeId == null
      ? _storage.remove(StorageKeys.defaultStoreId)
      : _storage.setString(StorageKeys.defaultStoreId, storeId);

  Future<String?> readAlertEmail() => _secure.readAlertEmail();

  /// Saves a valid email, or deletes it when [email] is empty.
  /// Throws [ArgumentError] for an invalid address: data is checked here, at
  /// the boundary, even though the form validates it too.
  Future<void> saveAlertEmail(String email) {
    final value = email.trim();
    if (value.isEmpty) return _secure.deleteAlertEmail();
    if (!isValidEmail(value)) throw ArgumentError.value(email, 'email', 'Not a valid email');
    return _secure.writeAlertEmail(value);
  }
}
