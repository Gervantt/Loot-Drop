import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/theme/app_tokens.dart';
import '../models/store.dart';
import '../services/image_loader.dart';

/// Square store icon with rounded corners; the store's first letter when the
/// icon is unknown or fails to load.
class StoreTile extends StatelessWidget {
  const StoreTile({super.key, required this.store, this.size = AppSizes.storeLogoTile, this.useLogo = true});

  /// null while the store list is still loading.
  final Store? store;
  final double size;

  /// Logo (bigger artwork) for 40 dp tiles, icon for the small 20 dp ones.
  final bool useLogo;

  @override
  Widget build(BuildContext context) {
    final loader = context.watch<ImageLoader>();
    final scheme = Theme.of(context).colorScheme;
    final small = size < 32;
    final letter = Center(
      child: Text(
        store?.initial ?? '·',
        style: TextStyle(
          fontSize: small ? 11 : 16,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
          height: 1,
        ),
        textScaler: TextScaler.noScaling, // the tile has a fixed size
      ),
    );
    final url = useLogo ? store?.logoUrl : store?.iconUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(small ? AppRadius.xs : AppRadius.md),
      child: Container(
        width: size,
        height: size,
        color: scheme.surfaceContainerHigh,
        padding: EdgeInsets.all(small ? 2 : 6),
        child: url == null || url.isEmpty
            ? letter
            : Image(
                image: loader.provider(url),
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => letter,
              ),
      ),
    );
  }
}
