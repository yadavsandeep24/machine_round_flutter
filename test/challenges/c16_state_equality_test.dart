import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c16_state_equality/buggy.dart';
import 'package:machine_round/challenges/c16_state_equality/fixed.dart';
import 'package:machine_round/challenges/c16_state_equality/shared.dart';

Future<int> buildsAfterThreeSamePolls(WidgetTester tester, Widget w) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: w)));
  await tester.pump();
  BalanceRowCounter.builds = 0;
  for (var i = 0; i < 3; i++) {
    await tester.tap(find.text('Poll (same balance)'));
    await tester.pump();
  }
  return BalanceRowCounter.builds;
}

void main() {
  testWidgets('buggy: identical data rebuilds the balance every poll', (tester) async {
    expect(await buildsAfterThreeSamePolls(tester, const BalanceBuggy()), 3);
  });

  testWidgets('fixed: equal states are skipped', (tester) async {
    expect(await buildsAfterThreeSamePolls(tester, const BalanceFixed()), 0);
  });
}
