import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/settings_repository.dart';

/// Holds one bool: is dark mode on. MaterialApp rebuilds from it.
/// The start value is read from disk in main.dart BEFORE runApp, so the very
/// first frame already uses the saved theme (no light→dark flash).
class ThemeCubit extends Cubit<bool> {
  ThemeCubit(this._settings, {required bool initialIsDark}) : super(initialIsDark);

  final SettingsRepository _settings;

  bool get isDark => state;

  Future<void> toggle() => setDark(!state);

  Future<void> setDark(bool isDark) async {
    if (isDark == state) return;
    // UI: MaterialApp switches themeMode, every widget recolors.
    emit(isDark);
    await _settings.saveIsDark(isDark);
  }
}
