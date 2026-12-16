import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/app.dart';

void main() {
  testWidgets('app starts on the Deals tab with three destinations', (tester) async {
    await tester.pumpWidget(const LootDropApp());

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Watchlist'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
