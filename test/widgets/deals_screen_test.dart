import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/widgets/deal_card.dart';
import 'package:lootdrop/widgets/error_view.dart';
import 'package:lootdrop/widgets/offline_banner.dart';

import '../helpers/fake_backend.dart';
import '../helpers/test_app.dart';

void main() {
  searchAndFilterTests();

  testWidgets('shows the deal list when the API answers', (tester) async {
    await pumpLootDrop(tester, FakeBackend());

    expect(find.byType(DealCard), findsWidgets);
    expect(find.text('Game 1'), findsOneWidget);
    expect(find.text('Steam'), findsWidgets); // store name from StoresCubit
  });

  testWidgets('error view → tap Retry → list', (tester) async {
    final backend = FakeBackend(online: false);
    await pumpLootDrop(tester, backend);

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('No connection'), findsOneWidget);
    expect(find.byType(DealCard), findsNothing);

    backend.online = true;
    await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorView), findsNothing);
    expect(find.text('Game 1'), findsOneWidget);
  });

  testWidgets('offline with a saved feed shows the cache and the banner', (tester) async {
    final backend = FakeBackend();
    await pumpLootDrop(tester, backend); // first run saves the cache
    backend.online = false;

    await tester.fling(find.byType(DealCard).first, const Offset(0, 400), 1000); // pull to refresh
    await tester.pumpAndSettle();

    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(find.text('Game 1'), findsOneWidget);
  });
}

void searchAndFilterTests() {
  testWidgets('typing searches after the debounce; empty result offers a reset', (tester) async {
    final backend = FakeBackend();
    await pumpLootDrop(tester, backend);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump(const Duration(milliseconds: 100));
    expect(backend.requests.where((u) => u.queryParameters['title'] == 'zzz'), isEmpty); // still waiting
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('No deals found'), findsOneWidget);
    expect(find.textContaining('Nothing matches “zzz”'), findsOneWidget);

    await tester.tap(find.text('Clear search & filters'));
    await tester.pumpAndSettle();
    expect(find.text('Game 1'), findsOneWidget);
    expect(find.text('zzz'), findsNothing); // field cleared too
  });

  testWidgets('price chip sends upperPrice; tapping it again clears it', (tester) async {
    final backend = FakeBackend();
    await pumpLootDrop(tester, backend);

    await tester.tap(find.text('Under \$5'));
    await tester.pumpAndSettle();
    expect(backend.requests.last.queryParameters['upperPrice'], '5');

    await tester.tap(find.text('Under \$5'));
    await tester.pumpAndSettle();
    expect(backend.requests.last.queryParameters.containsKey('upperPrice'), isFalse);
  });

  testWidgets('store chips come from the stores endpoint', (tester) async {
    final backend = FakeBackend();
    await pumpLootDrop(tester, backend);

    await tester.tap(find.widgetWithText(FilterChip, 'GOG'));
    await tester.pumpAndSettle();
    expect(backend.requests.last.queryParameters['storeID'], '7');
  });
}
