import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c13_animated_builder_child/buggy.dart';
import 'package:machine_round/challenges/c13_animated_builder_child/fixed.dart';
import 'package:machine_round/challenges/c13_animated_builder_child/shared.dart';

Future<int> buildsDuring30Frames(WidgetTester tester, Widget w) async {
  ExpensiveCard.debugBuilds = 0;
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: w)));
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  final builds = ExpensiveCard.debugBuilds;
  await tester.pumpWidget(const SizedBox()); // stop the repeating animation
  return builds;
}

void main() {
  testWidgets('buggy: the static card rebuilds on every frame', (tester) async {
    expect(await buildsDuring30Frames(tester, const PulseBuggy()), greaterThan(25));
  });

  testWidgets('fixed: the card is built once and reused', (tester) async {
    expect(await buildsDuring30Frames(tester, const PulseFixed()), 1);
  });
}
