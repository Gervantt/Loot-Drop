import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_backend.dart';
import 'helpers/test_app.dart';

void main() {
  testWidgets('app starts on the Deals tab with three destinations', (tester) async {
    await pumpLootDrop(tester, FakeBackend());

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('LootDrop'), findsOneWidget);
    expect(find.text('Watchlist'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
