import 'dart:async';

import 'package:flutter/widgets.dart';

import 'app_routes.dart';
import 'deep_link_parser.dart';

/// Listens to incoming links (cold start and while running) and pushes the
/// game detail screen for narxoz://store/product/{gameID}.
/// The stream is injected: app_links in the app, a StreamController in tests.
class DeepLinkListener extends StatefulWidget {
  const DeepLinkListener({super.key, required this.links, required this.navigatorKey, required this.child});

  final Stream<Uri> links;
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  State<DeepLinkListener> createState() => _DeepLinkListenerState();
}

class _DeepLinkListenerState extends State<DeepLinkListener> {
  StreamSubscription<Uri>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = widget.links.listen(_open);
  }

  void _open(Uri uri) {
    final gameID = DeepLinks.gameIdFrom(uri);
    if (gameID == null) return; // unknown link: stay where we are
    final navigator = widget.navigatorKey.currentState;
    if (navigator == null) {
      // Cold start: the Navigator may not exist yet, try after this frame.
      WidgetsBinding.instance.addPostFrameCallback((_) => _open(uri));
      return;
    }
    navigator.pushNamed(AppRoutes.gameDetail, arguments: GameDetailArgs(gameID: gameID));
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
