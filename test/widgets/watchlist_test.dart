import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/widgets/watch_tile.dart';

import '../helpers/fake_backend.dart';
import '../helpers/test_app.dart';

/// Text of the badge on the Watchlist destination, or null when hidden.
String? badgeText(WidgetTester tester) {
  final badges = tester.widgetList<Badge>(find.byType(Badge)).where((b) => b.isLabelVisible);
  if (badges.isEmpty) return null;
  return ((badges.first.label! as Text).data);
}

void main() {
  testWidgets('adding on the detail screen updates the nav badge', (tester) async {
    await pumpLootDrop(tester, FakeBackend());
    expect(badgeText(tester), isNull); // hidden at 0

    await tester.tap(find.text('Game 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to Watchlist'));
    await tester.pumpAndSettle();

    expect(find.text('In Watchlist'), findsOneWidget);
    expect(find.text('Added to Watchlist'), findsOneWidget); // SnackBar

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(badgeText(tester), '1');
  });

  testWidgets('heart on a card saves; swipe removes; Undo restores', (tester) async {
    await pumpLootDrop(tester, FakeBackend());

    await tester.tap(find.byTooltip('Add to Watchlist').first);
    await tester.pumpAndSettle();
    expect(badgeText(tester), '1');

    await tester.tap(find.text('Watchlist'));
    await tester.pumpAndSettle();
    expect(find.byType(WatchTile), findsOneWidget);
    expect(find.text('Saved at \$4.99 · no change'), findsOneWidget);

    await tester.drag(find.byType(WatchTile), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.byType(WatchTile), findsNothing);
    expect(find.text('Nothing saved yet'), findsOneWidget);
    expect(badgeText(tester), isNull);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.byType(WatchTile), findsOneWidget);
    expect(badgeText(tester), '1');
  });

  testWidgets('empty Watchlist "Browse deals" switches to the Deals tab', (tester) async {
    await pumpLootDrop(tester, FakeBackend());
    await tester.tap(find.text('Watchlist'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Browse deals'));
    await tester.pumpAndSettle();
    expect(find.text('Game 1'), findsOneWidget);
  });
}
