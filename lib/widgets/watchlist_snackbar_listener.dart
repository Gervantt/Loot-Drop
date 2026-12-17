import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/watchlist/watchlist_cubit.dart';

/// Shows "Removed · Undo" / "Added · Undo" whenever the Watchlist changes.
/// A SnackBar is a side effect, not part of the UI tree, so it belongs in a
/// BlocListener, not in a BlocBuilder. Placed once above the Navigator, so it
/// works from every screen (deal cards, detail FAB, swipe-to-remove).
class WatchlistSnackBarListener extends StatelessWidget {
  const WatchlistSnackBarListener({super.key, required this.messengerKey, required this.child});

  final GlobalKey<ScaffoldMessengerState> messengerKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<WatchlistCubit, WatchlistState>(
      // Only a NEW add/remove; price refreshes and Undo itself don't count.
      listenWhen: (previous, current) =>
          current.lastChange != null && current.lastChange != previous.lastChange,
      listener: (context, state) {
        final change = state.lastChange!;
        final removed = change.action == WatchlistAction.removed;
        messengerKey.currentState
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                removed ? 'Removed “${change.item.title}”' : 'Added to Watchlist',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              action: SnackBarAction(
                label: 'Undo',
                // Callback → read.
                onPressed: () => context.read<WatchlistCubit>().undo(),
              ),
            ),
          );
      },
      child: child,
    );
  }
}
