import 'package:flutter/material.dart';

import 'shared.dart';

/// FAST: wrap the part that changes often in a `RepaintBoundary`: it gets its
/// own layer, so its repaints no longer repaint the chart. Verify with
/// DevTools "Highlight repaints". (For fades, `FadeTransition` /
/// `AnimatedOpacity` instead of `Opacity` + setState.) Don't sprinkle
/// boundaries everywhere: each layer costs memory.
class StatementFixed extends StatelessWidget {
  const StatementFixed({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const RepaintBoundary(
        child: SizedBox(height: 24, width: double.infinity, child: TickingClock()),
      ),
      SizedBox(
        height: 200,
        width: double.infinity,
        child: CustomPaint(painter: SpendChartPainter()),
      ),
    ],
  );
}
