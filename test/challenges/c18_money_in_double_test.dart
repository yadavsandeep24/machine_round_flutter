import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c18_money_in_double/buggy.dart';
import 'package:machine_round/challenges/c18_money_in_double/fixed.dart';

void main() {
  test('buggy: doubles drift and splits do not add up', () {
    expect(cartTotalBuggy([0.1, 0.2]), isNot(0.3));
    expect(splitBuggy(100, 3).first, 33.333333333333336);
  });

  test('fixed: integer paise are exact and splits add back to the total', () {
    expect(cartTotalFixed([10, 20]), 30);
    final parts = splitFixed(10000, 3);
    expect(parts, [3334, 3333, 3333]);
    expect(parts.reduce((a, b) => a + b), 10000);
    expect(formatPaise(3334), '₹33.34');
  });
}
