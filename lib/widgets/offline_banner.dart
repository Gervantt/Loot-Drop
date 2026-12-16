import 'package:flutter/material.dart';

import '../core/theme/app_tokens.dart';
import '../core/utils/formatters.dart';

/// "Offline: showing saved deals" banner above a cached list.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.onRetry, this.updatedAt, this.now});

  final VoidCallback onRetry;

  /// When the saved deals were downloaded.
  final DateTime? updatedAt;

  /// Injected by tests; defaults to the current time.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final saved = updatedAt;
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.sm, AppSpace.xs, AppSpace.sm),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Icon(Icons.wifi_off, size: 20, color: scheme.onSurfaceVariant),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Offline: showing saved deals', style: text.titleSmall),
                if (saved != null)
                  Text(
                    'Last updated ${formatRelativeDateTime(saved, now ?? DateTime.now())}',
                    style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
