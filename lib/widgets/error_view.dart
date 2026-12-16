import 'package:flutter/material.dart';

import '../core/theme/app_tokens.dart';

/// Full-area error: red disc with an icon, title, message and a Retry button.
/// [onRetry] is a callback, so this widget knows nothing about blocs.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    this.title = 'No connection',
    this.icon = Icons.wifi_off,
  });

  final String title;
  final String message;
  final IconData icon;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppSizes.emptyStateDisc,
                height: AppSizes.emptyStateDisc,
                decoration: BoxDecoration(color: scheme.errorContainer, shape: BoxShape.circle),
                child: Icon(icon, size: 44, color: scheme.onErrorContainer),
              ),
              const SizedBox(height: AppSpace.xl),
              Text(title, style: text.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: AppSpace.sm),
              Text(
                message,
                style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpace.xl),
              FilledButton.icon(
                onPressed: onRetry,
                style: FilledButton.styleFrom(minimumSize: const Size(200, AppSizes.primaryButtonHeight)),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
