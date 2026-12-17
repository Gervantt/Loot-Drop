import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/app.dart';
import 'package:lootdrop/repositories/deals_repository.dart';
import 'package:lootdrop/repositories/settings_repository.dart';
import 'package:lootdrop/repositories/watchlist_repository.dart';
import 'package:lootdrop/services/cheapshark_api.dart';
import 'package:lootdrop/services/local_storage.dart';
import 'package:lootdrop/services/secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_backend.dart';
import 'fakes.dart';

/// Starts the real app (real blocs + repositories) on top of [backend] and
/// in-memory SharedPreferences, reading saved state the same way main.dart
/// does. With [freshInstall] false the values saved by a previous run are
/// kept, which simulates killing and restarting the app.
Future<void> pumpLootDrop(
  WidgetTester tester,
  FakeBackend backend, {
  Map<String, Object> prefs = const {},
  bool freshInstall = true,
  bool systemIsDark = true,
  Size size = const Size(360, 800),
  Stream<Uri> deepLinks = const Stream.empty(),
}) async {
  // Phone-sized logical screen (1 px = 1 dp), like the design screenshots.
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  if (freshInstall) {
    SharedPreferences.setMockInitialValues(prefs);
    FlutterSecureStorage.setMockInitialValues({});
  }
  SharedPreferences.resetStatic(); // forget the old instance, re-read "disk"
  final storage = LocalStorage(await SharedPreferences.getInstance());

  final settingsRepository = SettingsRepository(storage, SecureStorage());
  final watchlistRepository = WatchlistRepository(storage);
  final dealsRepository = DealsRepository(
    api: CheapSharkApi(backend.client),
    storage: storage,
    images: const FakeImageLoader(),
  );

  await tester.pumpWidget(
    LootDropApp(
      // A new key = a brand-new widget tree, like a fresh process.
      key: UniqueKey(),
      dealsRepository: dealsRepository,
      watchlistRepository: watchlistRepository,
      settingsRepository: settingsRepository,
      imageLoader: const FakeImageLoader(),
      initialIsDark: settingsRepository.savedIsDark ?? systemIsDark,
      initialWatchlist: watchlistRepository.load(),
      initialStoreId: settingsRepository.defaultStoreId,
      deepLinks: deepLinks,
    ),
  );
  await tester.pumpAndSettle();
}
