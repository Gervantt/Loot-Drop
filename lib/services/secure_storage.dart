import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Encrypted storage for personal data (the price-alert email).
/// Kept apart from SharedPreferences, which is a plain XML file on Android.
/// On Android the value is encrypted with AES-GCM, and that AES key is itself
/// protected by a key in the Android Keystore (hardware-backed where available).
class SecureStorage {
  SecureStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage(aOptions: AndroidOptions());

  final FlutterSecureStorage _storage;

  static const String _alertEmailKey = 'alert_email';

  Future<String?> readAlertEmail() => _storage.read(key: _alertEmailKey);

  Future<void> writeAlertEmail(String email) => _storage.write(key: _alertEmailKey, value: email);

  Future<void> deleteAlertEmail() => _storage.delete(key: _alertEmailKey);
}
