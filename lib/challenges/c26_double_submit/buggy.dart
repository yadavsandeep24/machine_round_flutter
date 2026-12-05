import 'package:flutter/material.dart';

/// BUG: "customer was charged twice". The Pay button stays enabled while the
/// request is in flight, so a double tap (or an impatient second tap on a slow
/// network) sends two payments.
class PayButtonBuggy extends StatelessWidget {
  const PayButtonBuggy({required this.pay, super.key});

  final Future<void> Function() pay;

  @override
  Widget build(BuildContext context) => Center(
    child: FilledButton(onPressed: () async => pay(), child: const Text('Pay ₹499')),
  );
}
