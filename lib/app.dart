import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'blocs/deals/deals_bloc.dart';
import 'blocs/settings/settings_cubit.dart';
import 'blocs/stores/stores_cubit.dart';
import 'blocs/theme/theme_cubit.dart';
import 'blocs/watchlist/watchlist_cubit.dart';
import 'core/app_info.dart';
import 'core/routing/app_router.dart';
import 'core/routing/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'models/deal_filters.dart';
import 'models/watch_item.dart';
import 'repositories/deals_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/watchlist_repository.dart';
import 'services/image_loader.dart';
import 'widgets/watchlist_snackbar_listener.dart';

/// Root widget. Repositories go in through the constructor (main.dart builds
/// them; tests pass fakes), blocs are created here once for the whole app.
class LootDropApp extends StatelessWidget {
  const LootDropApp({
    super.key,
    required this.dealsRepository,
    required this.watchlistRepository,
    required this.settingsRepository,
    this.imageLoader = const ImageLoader(),
    this.initialIsDark = true,
    this.initialWatchlist = const [],
    this.initialStoreId,
  });

  final DealsRepository dealsRepository;
  final WatchlistRepository watchlistRepository;
  final SettingsRepository settingsRepository;
  final ImageLoader imageLoader;
  final bool initialIsDark;
  final List<WatchItem> initialWatchlist;

  /// Default store chosen in Settings (null = All stores).
  final String? initialStoreId;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: dealsRepository),
        RepositoryProvider.value(value: watchlistRepository),
        RepositoryProvider.value(value: settingsRepository),
        RepositoryProvider.value(value: imageLoader),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit(settingsRepository, initialIsDark: initialIsDark)),
          BlocProvider(
            create: (_) =>
                WatchlistCubit(watchlistRepository, dealsRepository, initialItems: initialWatchlist),
          ),
          BlocProvider(create: (_) => StoresCubit(dealsRepository)..load()),
          BlocProvider(create: (_) => SettingsCubit(settingsRepository, dealsRepository)..load()),
          BlocProvider(
            create: (_) =>
                DealsBloc(dealsRepository, initialFilters: DealFilters(storeId: initialStoreId))
                  ..add(const DealsStarted()),
          ),
        ],
        child: const _AppView(),
      ),
    );
  }
}

/// Stateful only to keep the global keys alive across theme rebuilds.
class _AppView extends StatefulWidget {
  const _AppView();

  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, bool>(
      builder: (context, isDark) => MaterialApp(
        title: AppInfo.name,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
        scaffoldMessengerKey: _messengerKey,
        initialRoute: AppRoutes.home,
        onGenerateRoute: AppRouter.onGenerateRoute,
        builder: (context, child) =>
            WatchlistSnackBarListener(messengerKey: _messengerKey, child: child ?? const SizedBox()),
      ),
    );
  }
}
