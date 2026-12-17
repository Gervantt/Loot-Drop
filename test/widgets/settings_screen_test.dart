import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/screens/home_shell.dart';

import '../helpers/fake_backend.dart';
import '../helpers/test_app.dart';

Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.text('Settings'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('dark mode switch changes the theme', (tester) async {
    await pumpLootDrop(tester, FakeBackend(), systemIsDark: true);
    await openSettings(tester);

    expect(find.text('On'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(find.text('Off'), findsOneWidget);
    expect(Theme.of(tester.element(find.byType(HomeShell))).brightness, Brightness.light);
  });

  testWidgets('alert email: invalid is refused, valid is saved securely', (tester) async {
    await pumpLootDrop(tester, FakeBackend());
    await openSettings(tester);

    await tester.tap(find.text('Alert email'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'oops');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter an email like name@example.com'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'me@example.com');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('me@example.com'), findsOneWidget);
    expect(await const FlutterSecureStorage().read(key: 'alert_email'), 'me@example.com');
  });

  testWidgets('default store is saved and applied to the feed', (tester) async {
    final backend = FakeBackend();
    await pumpLootDrop(tester, backend);
    await openSettings(tester);

    await tester.tap(find.text('Default store filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('GOG').last);
    await tester.pumpAndSettle();

    expect(find.text('GOG'), findsWidgets);
    expect(backend.requests.last.queryParameters['storeID'], '7');
  });

  testWidgets('clear cache asks first, then reports', (tester) async {
    await pumpLootDrop(tester, FakeBackend());
    await openSettings(tester);

    await tester.tap(find.text('Clear cached data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();

    expect(find.text('Cache cleared'), findsOneWidget);
    expect(find.textContaining('0 B of saved deals'), findsOneWidget);
  });
}
