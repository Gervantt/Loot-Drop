import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/settings/settings_cubit.dart';
import '../blocs/watchlist/watchlist_cubit.dart';
import 'deals_screen.dart';
import 'settings_screen.dart';
import 'watchlist_screen.dart';

/// Bottom-navigation shell with the three tabs: Deals, Watchlist, Settings.
/// IndexedStack keeps every tab alive, so scroll position and search survive
/// switching tabs.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // initState is not build → read, never watch. Refresh saved prices once.
    context.read<WatchlistCubit>().refreshPrices();
  }

  void _select(int index) {
    // Callback → read. The cache may have grown since Settings was last open.
    if (index == 2) context.read<SettingsCubit>().refreshCacheSize();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    // In build → watch: the badge rebuilds whenever the Watchlist changes,
    // also when a game is added from the detail screen on top of this one.
    final count = context.watch<WatchlistCubit>().state.count;

    final tabs = [
      const DealsScreen(),
      WatchlistScreen(onBrowseDeals: () => _select(0)),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          // Hidden tabs must not take part in Hero flights.
          for (var i = 0; i < tabs.length; i++) HeroMode(enabled: i == _index, child: tabs[i]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.sell_outlined),
            selectedIcon: Icon(Icons.sell),
            label: 'Deals',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              child: const Icon(Icons.favorite_border),
            ),
            selectedIcon: Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              child: const Icon(Icons.favorite),
            ),
            label: 'Watchlist',
          ),
          const NavigationDestination(icon: Icon(Icons.tune), label: 'Settings'),
        ],
      ),
    );
  }
}
