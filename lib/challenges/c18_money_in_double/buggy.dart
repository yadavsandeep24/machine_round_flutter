import 'package:flutter/material.dart';

/// BUG: "the bill shows ₹0.30000000000000004" / "the total is off by a paisa".
/// Binary floating point can't represent 0.1 exactly; errors add up.
double cartTotalBuggy(List<double> rupees) => rupees.fold(0, (a, b) => a + b);

/// Splitting a bill with doubles loses or invents paise.
List<double> splitBuggy(double rupees, int people) => List.filled(people, rupees / people);

class MoneyBuggy extends StatelessWidget {
  const MoneyBuggy({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      'Total of ₹0.10 + ₹0.20 = ₹${cartTotalBuggy([0.1, 0.2])}\n'
      'Split ₹100 three ways: ${splitBuggy(100, 3).map((e) => '₹$e').join(', ')}',
      textAlign: TextAlign.center,
    ),
  );
}
