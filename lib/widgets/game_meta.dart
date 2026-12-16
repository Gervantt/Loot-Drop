import 'package:flutter/material.dart';

import '../core/theme/app_tokens.dart';

/// Thumb-up icon + Steam rating text ("Very Positive").
class RatingLabel extends StatelessWidget {
  const RatingLabel({super.key, required this.text, this.fontSize = 12});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.thumb_up_outlined, size: 14, color: color),
        const SizedBox(width: AppSpace.xs),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500, color: color),
          ),
        ),
      ],
    );
  }
}

/// Outlined "MC 86" Metacritic chip. Only shown when the score is above 0.
class McChip extends StatelessWidget {
  const McChip({super.key, required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outline),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        child: Text(
          'MC $score',
          style: TextStyle(
            fontSize: 11,
            height: 14 / 11,
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
        ),
      ),
    );
  }
}
