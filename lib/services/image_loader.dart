import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Where game and store images come from. Images are cached on disk by
/// cached_network_image, so they also show while offline.
///
/// Injected (not called statically) so widget tests can swap in an in-memory
/// version: the disk cache needs platform plugins that tests don't have.
class ImageLoader {
  const ImageLoader();

  ImageProvider provider(String url) => CachedNetworkImageProvider(url);

  /// Deletes every cached image file (Settings → Clear cached data).
  Future<void> clear() => DefaultCacheManager().emptyCache();
}
