import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/screens/game_detail_screen.dart';
import 'package:lootdrop/widgets/cheapest_ever_card.dart';
import 'package:lootdrop/widgets/error_view.dart';
import 'package:lootdrop/widgets/store_price_row.dart';

import '../helpers/fake_backend.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('tapping a card opens the detail with a shared Hero and store prices', (tester) async {
    await pumpLootDrop(tester, FakeBackend());

    expect(find.byWidgetPredicate((w) => w is Hero && w.tag == 'deal-image-1'), findsOneWidget);
    await tester.tap(find.text('Game 1'));
    await tester.pumpAndSettle();

    expect(find.byType(GameDetailScreen), findsOneWidget);
    expect(find.byType(CheapestEverCard), findsOneWidget);
    expect(find.text('\$3.99 on 14 Mar 2025'), findsOneWidget);
    expect(find.byType(StorePriceRow), findsNWidgets(2));
    expect(find.text('Best'), findsOneWidget);
    expect(find.text('Very Positive on Steam'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(GameDetailScreen), findsNothing);
  });

  testWidgets('detail error → Retry → prices', (tester) async {
    final backend = FakeBackend();
    await pumpLootDrop(tester, backend);
    backend.online = false;

    await tester.ensureVisible(find.text('Game 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Game 2'));
    await tester.pumpAndSettle();
    expect(find.byType(ErrorView), findsOneWidget);

    backend.online = true;
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Retry'));
    await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
    await tester.pumpAndSettle();
    expect(find.byType(ErrorView), findsNothing);
    expect(find.byType(StorePriceRow), findsNWidgets(2));
  });
}
