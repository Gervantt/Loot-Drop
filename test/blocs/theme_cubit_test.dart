import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/blocs/theme/theme_cubit.dart';
import 'package:lootdrop/repositories/settings_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late MockSettingsRepository settings;

  setUp(() {
    settings = MockSettingsRepository();
    when(() => settings.saveIsDark(any())).thenAnswer((_) async {});
  });

  test('starts with the value read before runApp', () {
    expect(ThemeCubit(settings, initialIsDark: false).state, isFalse);
  });

  blocTest<ThemeCubit, bool>(
    'toggle flips dark mode and saves each change to disk',
    build: () => ThemeCubit(settings, initialIsDark: true),
    act: (cubit) async {
      await cubit.toggle();
      await cubit.toggle();
    },
    expect: () => [false, true],
    verify: (_) {
      verify(() => settings.saveIsDark(false)).called(1);
      verify(() => settings.saveIsDark(true)).called(1);
    },
  );

  blocTest<ThemeCubit, bool>(
    'setDark with the current value does nothing',
    build: () => ThemeCubit(settings, initialIsDark: true),
    act: (cubit) => cubit.setDark(true),
    expect: () => const <bool>[],
    verify: (_) => verifyNever(() => settings.saveIsDark(any())),
  );
}
