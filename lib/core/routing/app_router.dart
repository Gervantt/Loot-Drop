import 'package:flutter/material.dart';

import '../../models/deal.dart';
import '../../models/watch_item.dart';
import '../../screens/game_detail_screen.dart';
import '../../screens/home_shell.dart';
import 'app_routes.dart';

/// Route table for MaterialApp.onGenerateRoute.
abstract final class AppRouter {
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    return switch (settings.name) {
      AppRoutes.home => MaterialPageRoute(settings: settings, builder: (_) => const HomeShell()),
      AppRoutes.gameDetail when settings.arguments is GameDetailArgs => MaterialPageRoute(
        settings: settings,
        builder: (_) => GameDetailScreen(args: settings.arguments! as GameDetailArgs),
      ),
      _ => null,
    };
  }

  /// Opens the detail screen for a card (called from onTap callbacks).
  static Future<void> openDeal(BuildContext context, Deal deal) {
    return Navigator.of(context).pushNamed(
      AppRoutes.gameDetail,
      arguments: GameDetailArgs(
        gameID: deal.gameID,
        title: deal.title,
        imageUrl: deal.imageUrl,
        fallbackImageUrl: deal.thumb,
        steamRatingText: deal.steamRatingText,
        metacriticScore: deal.metacriticScore,
      ),
    );
  }

  /// Opens the detail screen for a saved game.
  static Future<void> openWatchItem(BuildContext context, WatchItem item) {
    return Navigator.of(context).pushNamed(
      AppRoutes.gameDetail,
      arguments: GameDetailArgs(
        gameID: item.gameID,
        title: item.title,
        imageUrl: item.imageUrl,
        fallbackImageUrl: item.thumb,
      ),
    );
  }
}
