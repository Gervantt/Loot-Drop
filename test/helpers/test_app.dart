import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/app.dart';
import 'package:lootdrop/repositories/deals_repository.dart';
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
}) async {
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
      imageLoader: const FakeImageLoader(),
      initialIsDark: isDark,
    ),
  );
  await tester.pumpAndSettle();
}
