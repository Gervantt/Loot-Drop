import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'repositories/deals_repository.dart';
import 'repositories/watchlist_repository.dart';
import 'services/cheapshark_api.dart';
import 'services/local_storage.dart';

Future<void> main() async {
  // Plugins (SharedPreferences) need the binding before runApp.
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorage(prefs);

  final dealsRepository = DealsRepository(api: CheapSharkApi(http.Client()), storage: storage);

  final watchlistRepository = WatchlistRepository(storage);

  runApp(LootDropApp(dealsRepository: dealsRepository, watchlistRepository: watchlistRepository));
}
