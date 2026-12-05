import 'package:flutter/material.dart';

/// FIX: integer minor units (paise) everywhere; format only for display. When
/// splitting, give the remainder paise to the first people so the parts add
/// up exactly to the total.
int cartTotalFixed(List<int> paise) => paise.fold(0, (a, b) => a + b);

List<int> splitFixed(int paise, int people) {
  final base = paise ~/ people;
  final remainder = paise % people;
  return [for (var i = 0; i < people; i++) base + (i < remainder ? 1 : 0)];
}

String formatPaise(int paise) => '₹${paise ~/ 100}.${(paise % 100).toString().padLeft(2, '0')}';

class MoneyFixed extends StatelessWidget {
  const MoneyFixed({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      'Total of ₹0.10 + ₹0.20 = ${formatPaise(cartTotalFixed([10, 20]))}\n'
      'Split ₹100 three ways: ${splitFixed(10000, 3).map(formatPaise).join(', ')}',
      textAlign: TextAlign.center,
    ),
  );
}
