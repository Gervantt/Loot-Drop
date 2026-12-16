import 'package:flutter_bloc/flutter_bloc.dart';

/// Holds one bool: is dark mode on. MaterialApp rebuilds from it.
class ThemeCubit extends Cubit<bool> {
  ThemeCubit({bool initialIsDark = true}) : super(initialIsDark);

  bool get isDark => state;

  void toggle() {
    // UI: MaterialApp switches themeMode, every widget recolors.
    emit(!state);
  }
}
