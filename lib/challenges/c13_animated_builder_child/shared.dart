import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// An "expensive" subtree: in a real app a card with images and text.
class ExpensiveCard extends StatelessWidget {
  const ExpensiveCard({super.key});

  @visibleForTesting
  static int debugBuilds = 0;

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) debugBuilds++;
    return const Card(
      child: Padding(padding: EdgeInsets.all(24), child: Text('Premium plan · ₹499/month')),
    );
  }
}
