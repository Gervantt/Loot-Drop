import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'repositories/deals_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/watchlist_repository.dart';
import 'services/cheapshark_api.dart';
import 'services/local_storage.dart';
import 'services/secure_storage.dart';

Future<void> main() async {
  // Plugins (SharedPreferences) need the binding before runApp.
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorage(prefs);

  final settingsRepository = SettingsRepository(storage, SecureStorage());
  final watchlistRepository = WatchlistRepository(storage);
  final dealsRepository = DealsRepository(api: CheapSharkApi(http.Client()), storage: storage);

  // Read saved state BEFORE runApp and hand it to the cubits as their
  // initial state → the first frame already has the right theme and badge.
  final systemIsDark = WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark;
  final initialIsDark = settingsRepository.savedIsDark ?? systemIsDark;
  final initialWatchlist = watchlistRepository.load();

  runApp(
    LootDropApp(
      dealsRepository: dealsRepository,
      watchlistRepository: watchlistRepository,
      settingsRepository: settingsRepository,
      initialIsDark: initialIsDark,
      initialWatchlist: initialWatchlist,
      initialStoreId: settingsRepository.defaultStoreId,
      // narxoz://store/product/{id}; emits the cold-start link too.
      deepLinks: AppLinks().uriLinkStream,
    ),
  );
}
