/// Deep links: narxoz://store/product/{gameID}
///
/// Test on an emulator:
///   adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/612"
abstract final class DeepLinks {
  static const String scheme = 'narxoz';
  static const String host = 'store';

  static final RegExp _numericId = RegExp(r'^\d+$');

  /// The game id from a supported link, or null for anything else.
  /// narxoz://store/product/612 → host "store", path segments [product, 612].
  static String? gameIdFrom(Uri uri) {
    if (uri.scheme != scheme || uri.host != host) return null;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.length != 2 || segments.first != 'product') return null;
    final id = segments.last;
    return _numericId.hasMatch(id) ? id : null; // CheapShark game ids are numbers
  }

  static Uri forGame(String gameID) => Uri(scheme: scheme, host: host, path: '/product/$gameID');
}
