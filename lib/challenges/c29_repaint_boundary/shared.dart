import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// A chart that is expensive to paint. Counts its paints (debug only).
class SpendChartPainter extends CustomPainter {
  @visibleForTesting
  static int paints = 0;

  @override
  void paint(Canvas canvas, Size size) {
    if (kDebugMode) paints++;
    final paint = Paint()..color = Colors.indigo;
    for (var i = 0; i < 12; i++) {
      final h = size.height * ((i * 37) % 100) / 100;
      canvas.drawRect(
        Rect.fromLTWH(i * size.width / 12, size.height - h, size.width / 14, h),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(SpendChartPainter oldDelegate) => false;
}

/// A clock that repaints every second.
class TickingClock extends StatefulWidget {
  const TickingClock({super.key});

  @override
  State<TickingClock> createState() => _TickingClockState();
}

class _TickingClockState extends State<TickingClock> {
  int seconds = 0;
  late final Timer _timer = Timer.periodic(
    const Duration(seconds: 1),
    (_) => setState(() => seconds++),
  );

  @override
  void initState() {
    super.initState();
    _timer; // start it
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text('Session expires in ${300 - seconds}s');
}
