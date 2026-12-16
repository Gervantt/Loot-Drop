import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/theme/app_tokens.dart';
import '../services/image_loader.dart';

/// Game artwork at the fixed 460:215 ratio. Shows a flat placeholder while
/// loading, tries [fallbackUrl] if [url] fails, then an icon.
class GameImage extends StatelessWidget {
  const GameImage({super.key, required this.url, this.fallbackUrl});

  final String url;
  final String? fallbackUrl;

  @override
  Widget build(BuildContext context) {
    // The loader is a fixed service: watching it never triggers a rebuild.
    final loader = context.watch<ImageLoader>();
    final scheme = Theme.of(context).colorScheme;
    final placeholder = Center(
      child: Icon(Icons.sports_esports_outlined, color: scheme.onSurfaceVariant, size: 32),
    );

    Widget image(String src, Widget onError) => Image(
      image: loader.provider(src),
      fit: BoxFit.cover,
      gaplessPlayback: true,
      // Fades the picture in once loaded; the placeholder color shows before.
      frameBuilder: (context, child, frame, wasSyncLoaded) => wasSyncLoaded
          ? child
          : AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              child: child,
            ),
      errorBuilder: (context, error, stackTrace) => onError,
    );

    final fallback = fallbackUrl;
    final Widget content;
    if (url.isEmpty) {
      content = placeholder;
    } else if (fallback != null && fallback.isNotEmpty && fallback != url) {
      content = image(url, image(fallback, placeholder));
    } else {
      content = image(url, placeholder);
    }

    return AspectRatio(
      aspectRatio: AppSizes.thumbAspect,
      child: ColoredBox(
        color: scheme.surfaceContainer,
        child: SizedBox.expand(child: content),
      ),
    );
  }
}
