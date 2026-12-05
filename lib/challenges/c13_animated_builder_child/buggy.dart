import 'package:flutter/material.dart';

import 'shared.dart';

/// SLOW: "the pulsing card janks on low-end phones". The card is created
/// INSIDE the AnimatedBuilder's builder, so it is rebuilt on every animation
/// frame (60–120 times a second), although only the scale changes.
class PulseBuggy extends StatefulWidget {
  const PulseBuggy({super.key});

  @override
  State<PulseBuggy> createState() => _PulseBuggyState();
}

class _PulseBuggyState extends State<PulseBuggy> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
    child: AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Transform.scale(
        scale: 1 + _c.value * 0.05,
        // ignore: prefer_const_constructors (non-const on purpose: shows the rebuild)
        child: ExpensiveCard(),
      ),
    ),
  );
}
