import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lootdrop/blocs/theme/theme_cubit.dart';

void main() {
  group('ThemeCubit', () {
    test('starts with the initial value', () {
      expect(ThemeCubit(initialIsDark: false).state, isFalse);
    });

    blocTest<ThemeCubit, bool>(
      'toggle flips dark mode',
      build: () => ThemeCubit(initialIsDark: true),
      act: (cubit) => cubit
        ..toggle()
        ..toggle(),
      expect: () => [false, true],
    );
  });
}
