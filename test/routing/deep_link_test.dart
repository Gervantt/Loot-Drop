import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/core/routing/deep_link_parser.dart';
import 'package:lootdrop/screens/game_detail_screen.dart';
import 'package:lootdrop/widgets/store_price_row.dart';

import '../helpers/fake_backend.dart';
import '../helpers/test_app.dart';

void main() {
  group('DeepLinks.gameIdFrom', () {
    test('accepts narxoz://store/product/{numeric id}', () {
      expect(DeepLinks.gameIdFrom(Uri.parse('narxoz://store/product/612')), '612');
      expect(DeepLinks.gameIdFrom(Uri.parse('narxoz://store/product/612/')), '612');
      expect(DeepLinks.gameIdFrom(DeepLinks.forGame('42')), '42');
    });

    test('rejects other schemes, hosts, paths and ids', () {
      for (final link in [
        'https://store/product/612',
        'narxoz://shop/product/612',
        'narxoz://store/game/612',
        'narxoz://store/product',
        'narxoz://store/product/abc',
        'narxoz://store/product/612/extra',
      ]) {
        expect(DeepLinks.gameIdFrom(Uri.parse(link)), isNull, reason: link);
      }
    });
  });

  testWidgets('an incoming link opens the game detail screen', (tester) async {
    final links = StreamController<Uri>();
    addTearDown(links.close);
    final backend = FakeBackend();
    await pumpLootDrop(tester, backend, deepLinks: links.stream);

    links.add(Uri.parse('narxoz://store/product/612'));
    await tester.pumpAndSettle();

    expect(find.byType(GameDetailScreen), findsOneWidget);
    expect(backend.requests.last.queryParameters['id'], '612');
    expect(find.byType(StorePriceRow), findsNWidgets(2));
  });

  testWidgets('an unknown link is ignored', (tester) async {
    final links = StreamController<Uri>();
    addTearDown(links.close);
    await pumpLootDrop(tester, FakeBackend(), deepLinks: links.stream);

    links.add(Uri.parse('narxoz://store/cart'));
    await tester.pumpAndSettle();
    expect(find.byType(GameDetailScreen), findsNothing);
  });
}
