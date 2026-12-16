import 'package:flutter/material.dart';

import '../core/theme/app_tokens.dart';

/// Grey placeholder shaped like a deal card, shown while the first page loads.
/// Pulses between two surface colors; static when animations are disabled.
class SkeletonCard extends StatefulWidget {
  const SkeletonCard({super.key});

  @override
  State<SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<SkeletonCard> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduced motion → no shimmer.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final bar = Color.lerp(
            scheme.surfaceContainerHigh,
            scheme.surfaceContainerHighest,
            _controller.value,
          )!;
          final block = Color.lerp(scheme.surfaceContainer, scheme.surfaceContainerHigh, _controller.value)!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: AppSizes.thumbAspect,
                child: ColoredBox(color: block),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.md, AppSpace.lg, AppSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Bar(color: bar, widthFactor: 0.82, height: 18),
                    const SizedBox(height: AppSpace.sm),
                    _Bar(color: bar, widthFactor: 0.54, height: 12),
                    const SizedBox(height: AppSpace.sm),
                    _Bar(color: bar, widthFactor: 0.40, height: 12),
                    const SizedBox(height: AppSpace.md),
                    _Bar(color: bar, width: 72, height: 24),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.color, required this.height, this.widthFactor, this.width});

  final Color color;
  final double height;
  final double? widthFactor;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppRadius.xs)),
    );
    return widthFactor == null ? box : FractionallySizedBox(widthFactor: widthFactor, child: box);
  }
}
