import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/app.dart';
import 'package:lootdrop/repositories/deals_repository.dart';
import 'package:lootdrop/repositories/watchlist_repository.dart';
import 'package:lootdrop/services/cheapshark_api.dart';
import 'package:lootdrop/services/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_backend.dart';
import 'fakes.dart';

/// Builds the real app (real blocs + repositories) on top of [backend] and
/// in-memory SharedPreferences, the same way main.dart does.
Future<void> pumpLootDrop(
  WidgetTester tester,
  FakeBackend backend, {
  Map<String, Object> prefs = const {},
  bool isDark = true,
  Size size = const Size(360, 800),
}) async {
  // Phone-sized logical screen (1 px = 1 dp), like the design screenshots.
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues(prefs);
  final storage = LocalStorage(await SharedPreferences.getInstance());
  final dealsRepository = DealsRepository(
    api: CheapSharkApi(backend.client),
    storage: storage,
    images: const FakeImageLoader(),
  );

  await tester.pumpWidget(
    LootDropApp(
      dealsRepository: dealsRepository,
      watchlistRepository: WatchlistRepository(storage),
      imageLoader: const FakeImageLoader(),
      initialIsDark: isDark,
    ),
  );
  await tester.pumpAndSettle();
}
