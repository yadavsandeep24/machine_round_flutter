import 'package:flutter/material.dart';

import 'shared.dart';

/// FAST: build the static subtree ONCE and pass it as `child`; the builder only
/// wraps it in the changing Transform. Even better for a pure scale: use
/// `ScaleTransition`, which doesn't rebuild at all (it only repaints).
class PulseFixed extends StatefulWidget {
  const PulseFixed({super.key});

  @override
  State<PulseFixed> createState() => _PulseFixedState();
}

class _PulseFixedState extends State<PulseFixed> with SingleTickerProviderStateMixin {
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
      // ignore: prefer_const_constructors (same widget as the buggy version)
      child: ExpensiveCard(),
      builder: (context, child) => Transform.scale(scale: 1 + _c.value * 0.05, child: child),
    ),
  );
}
