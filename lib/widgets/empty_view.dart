import 'package:flutter/material.dart';

import '../core/theme/app_tokens.dart';

/// Centered "nothing here" view: icon disc, title, message, optional button.
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.iconColor,
    this.actionLabel,
    this.onAction,
    this.filledAction = false,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;

  /// A plain string or a rich message (e.g. with an inline icon).
  final InlineSpan message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// FilledButton instead of OutlinedButton.
  final bool filledAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final label = actionLabel;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppSizes.emptyStateDisc,
                height: AppSizes.emptyStateDisc,
                decoration: BoxDecoration(color: scheme.surfaceContainer, shape: BoxShape.circle),
                child: Icon(icon, size: 44, color: iconColor ?? scheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpace.xl),
              Text(title, style: text.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: AppSpace.sm),
              Text.rich(
                message,
                style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              if (label != null && onAction != null) ...[
                const SizedBox(height: AppSpace.xl),
                if (filledAction)
                  FilledButton(onPressed: onAction, child: Text(label))
                else
                  OutlinedButton(onPressed: onAction, child: Text(label)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
