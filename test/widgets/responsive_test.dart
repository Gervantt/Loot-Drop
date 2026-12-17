import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/models/deal.dart';
import 'package:lootdrop/models/watch_item.dart';
import 'package:lootdrop/services/local_storage.dart';
import 'package:lootdrop/widgets/deal_card.dart';
import 'package:lootdrop/widgets/store_price_row.dart';
import 'package:lootdrop/widgets/watch_tile.dart';

import '../helpers/fake_backend.dart';
import '../helpers/test_app.dart';

/// Worst-case content: long titles, every meta item, big prices.
final List<Deal> _longDeals = [
  for (var i = 1; i <= 4; i++)
    Deal(
      dealID: 'd$i',
      gameID: '$i',
      title: 'Starforge Tactics: The Complete Collector’s Edition with Every Season Pass $i',
      storeID: '25',
      salePrice: 1234.99,
      normalPrice: 4999.99,
      savings: 75,
      metacriticScore: 86,
      steamRatingText: 'Overwhelmingly Positive',
    ),
];

/// A saved game that got cheaper, so the "Price dropped" chip renders.
final String _savedWatchlist = jsonEncode([
  WatchItem(
    gameID: '1',
    title: _longDeals.first.title,
    priceWhenSaved: 4999.99,
    currentPrice: 4999.99,
    bestStoreID: '25',
    savedAt: DateTime(2026, 12, 1),
  ).toJson(),
]);

/// A bottom-navigation destination (Settings also has a "Deals" header).
Finder _tab(String label) => find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

const _sizes = {'320x640': Size(320, 640), '360x800': Size(360, 800), '412x915': Size(412, 915)};

void main() {
  for (final entry in _sizes.entries) {
    for (final dark in [true, false]) {
      final name = '${entry.key} ${dark ? 'dark' : 'light'} text×1.3';

      testWidgets('no overflow on any screen: $name', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final backend = FakeBackend(deals: _longDeals);

        await pumpLootDrop(
          tester,
          backend,
          size: entry.value,
          systemIsDark: dark,
          prefs: {StorageKeys.watchlist: _savedWatchlist},
        );
        // Overflow errors fail the test by themselves; the finds check that
        // each screen really rendered its content.
        expect(find.byType(DealCard), findsWidgets);
        await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -1500));
        await tester.pumpAndSettle();

        await tester.tap(_tab('Watchlist'));
        await tester.pumpAndSettle();
        expect(find.byType(WatchTile), findsOneWidget);
        expect(find.textContaining('Price dropped'), findsOneWidget);

        await tester.tap(_tab('Settings'));
        await tester.pumpAndSettle();
        await tester.drag(find.byType(ListView).first, const Offset(0, -1500));
        await tester.pumpAndSettle();

        await tester.tap(_tab('Deals'));
        await tester.pumpAndSettle();
        await tester.drag(find.byType(CustomScrollView).first, const Offset(0, 1500));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(DealCard).first);
        await tester.pumpAndSettle();
        expect(find.byType(StorePriceRow), findsWidgets);
        await tester.drag(find.byType(CustomScrollView).last, const Offset(0, -1500));
        await tester.pumpAndSettle();
      });

      testWidgets('no overflow in error and empty states: $name', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final backend = FakeBackend(deals: const [], online: false);

        await pumpLootDrop(tester, backend, size: entry.value, systemIsDark: dark);
        expect(find.text('No connection'), findsOneWidget);

        backend.online = true;
        await tester.ensureVisible(find.widgetWithText(FilledButton, 'Retry'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
        await tester.pumpAndSettle();
        expect(find.text('No deals found'), findsOneWidget);

        await tester.tap(_tab('Watchlist'));
        await tester.pumpAndSettle();
        expect(find.text('Nothing saved yet'), findsOneWidget);
      });
    }
  }

  testWidgets('wide screens show two cards per row', (tester) async {
    await pumpLootDrop(tester, FakeBackend(deals: _longDeals), size: const Size(800, 1280));
    final first = tester.getTopLeft(find.byType(DealCard).at(0));
    final second = tester.getTopLeft(find.byType(DealCard).at(1));
    expect(second.dy, first.dy); // same row
    expect(second.dx, greaterThan(first.dx));
  });
}
