import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'blocs/theme/theme_cubit.dart';
import 'core/app_info.dart';
import 'core/theme/app_theme.dart';
import 'screens/home_shell.dart';

/// Root widget: provides the blocs and builds MaterialApp from ThemeCubit.
class LootDropApp extends StatelessWidget {
  const LootDropApp({super.key, this.initialIsDark = true});

  final bool initialIsDark;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ThemeCubit(initialIsDark: initialIsDark),
      child: BlocBuilder<ThemeCubit, bool>(
        builder: (context, isDark) => MaterialApp(
          title: AppInfo.name,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          home: const HomeShell(),
        ),
      ),
    );
  }
}
