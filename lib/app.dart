import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'blocs/deals/deals_bloc.dart';
import 'blocs/stores/stores_cubit.dart';
import 'blocs/theme/theme_cubit.dart';
import 'core/app_info.dart';
import 'core/routing/app_router.dart';
import 'core/routing/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'repositories/deals_repository.dart';
import 'services/image_loader.dart';

/// Root widget. Repositories go in through the constructor (main.dart builds
/// them; tests pass fakes), blocs are created here once for the whole app.
class LootDropApp extends StatelessWidget {
  const LootDropApp({
    super.key,
    required this.dealsRepository,
    this.imageLoader = const ImageLoader(),
    this.initialIsDark = true,
  });

  final DealsRepository dealsRepository;
  final ImageLoader imageLoader;
  final bool initialIsDark;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: dealsRepository),
        RepositoryProvider.value(value: imageLoader),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit(initialIsDark: initialIsDark)),
          BlocProvider(create: (_) => StoresCubit(dealsRepository)..load()),
          BlocProvider(create: (_) => DealsBloc(dealsRepository)..add(const DealsStarted())),
        ],
        child: BlocBuilder<ThemeCubit, bool>(
          builder: (context, isDark) => MaterialApp(
            title: AppInfo.name,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
            initialRoute: AppRoutes.home,
            onGenerateRoute: AppRouter.onGenerateRoute,
          ),
        ),
      ),
    );
  }
}
