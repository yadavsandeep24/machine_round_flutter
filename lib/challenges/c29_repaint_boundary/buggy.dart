import 'package:flutter/material.dart';

import 'shared.dart';

/// SLOW: "the statement screen janks while the session timer runs". The
/// clock and the chart share one paint layer, so every tick of the clock
/// REPAINTS the expensive chart too (rebuilding is not the problem here:
/// painting is). Same story for animating `Opacity` with setState.
class StatementBuggy extends StatelessWidget {
  const StatementBuggy({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      // Fixed-size slot: the text changing width must not re-lay out the column.
      const SizedBox(height: 24, width: double.infinity, child: TickingClock()),
      SizedBox(
        height: 200,
        width: double.infinity,
        child: CustomPaint(painter: SpendChartPainter()),
      ),
    ],
  );
}
