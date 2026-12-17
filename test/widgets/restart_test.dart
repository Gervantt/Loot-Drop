import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/blocs/theme/theme_cubit.dart';
import 'package:lootdrop/screens/home_shell.dart';
import 'package:lootdrop/widgets/offline_banner.dart';

import '../helpers/fake_backend.dart';
import '../helpers/test_app.dart';
import 'watchlist_test.dart' show badgeText;

Brightness currentBrightness(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(HomeShell))).brightness;

void main() {
  testWidgets('kill & restart: theme, watchlist and cached feed come back', (tester) async {
    final backend = FakeBackend();

    // First run: dark (system default), switch to light, save one game.
    await pumpLootDrop(tester, backend, systemIsDark: true);
    expect(currentBrightness(tester), Brightness.dark);
    await tester.element(find.byType(HomeShell)).read<ThemeCubit>().toggle();
    await tester.tap(find.byTooltip('Add to Watchlist').first);
    await tester.pumpAndSettle();
    expect(currentBrightness(tester), Brightness.light);
    expect(badgeText(tester), '1');

    // "Kill" the app, lose the network, start again from what is on disk.
    await tester.pumpWidget(const SizedBox());
    backend.online = false;
    await pumpLootDrop(tester, backend, freshInstall: false, systemIsDark: true);

    // Very first frame already right: saved light theme beats the dark system.
    expect(currentBrightness(tester), Brightness.light);
    expect(badgeText(tester), '1');
    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(find.text('Game 1'), findsOneWidget);
  });

  testWidgets('a fresh install follows the system theme', (tester) async {
    await pumpLootDrop(tester, FakeBackend(), systemIsDark: false);
    expect(currentBrightness(tester), Brightness.light);
    expect(badgeText(tester), isNull);
  });
}
