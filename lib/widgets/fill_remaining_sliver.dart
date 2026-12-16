import 'package:flutter/widgets.dart';

/// Centers [child] in the space left in a CustomScrollView. Unlike
/// SliverFillRemaining it simply grows (and scrolls) when the child is taller
/// than that space, so big text or small screens never overflow.
class FillRemainingSliver extends StatelessWidget {
  const FillRemainingSliver({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) => SliverToBoxAdapter(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.remainingPaintExtent),
          child: Center(child: child),
        ),
      ),
    );
  }
}
