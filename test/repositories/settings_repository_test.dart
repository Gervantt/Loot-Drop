import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/core/utils/validators.dart';
import 'package:lootdrop/repositories/settings_repository.dart';
import 'package:lootdrop/services/local_storage.dart';
import 'package:lootdrop/services/secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late SettingsRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    repository = SettingsRepository(LocalStorage(prefs), SecureStorage());
  });

  test('email validator', () {
    expect(isValidEmail('name@example.com'), isTrue);
    expect(isValidEmail('name@example'), isFalse);
    expect(isValidEmail('na me@example.com'), isFalse);
    expect(validateAlertEmail(''), isNull); // empty = no alerts
    expect(validateAlertEmail('nope'), isNotNull);
  });

  test('alert email goes to secure storage, never to SharedPreferences', () async {
    await repository.saveAlertEmail('  me@example.com ');

    expect(await repository.readAlertEmail(), 'me@example.com');
    expect(await const FlutterSecureStorage().read(key: 'alert_email'), 'me@example.com');
    for (final key in prefs.getKeys()) {
      expect('${prefs.get(key)}', isNot(contains('me@example.com')));
    }
  });

  test('an empty email deletes it; an invalid one is rejected', () async {
    await repository.saveAlertEmail('me@example.com');
    await repository.saveAlertEmail('');
    expect(await repository.readAlertEmail(), isNull);
    expect(() => repository.saveAlertEmail('not-an-email'), throwsArgumentError);
  });

  test('theme and default store are plain preferences', () async {
    expect(repository.savedIsDark, isNull);
    await repository.saveIsDark(false);
    await repository.saveDefaultStoreId('7');
    expect(repository.savedIsDark, isFalse);
    expect(repository.defaultStoreId, '7');
    await repository.saveDefaultStoreId(null);
    expect(repository.defaultStoreId, isNull);
  });
}
