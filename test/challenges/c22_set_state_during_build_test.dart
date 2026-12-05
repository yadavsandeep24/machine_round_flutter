import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c22_set_state_during_build/buggy.dart';
import 'package:machine_round/challenges/c22_set_state_during_build/fixed.dart';

import '_errors.dart';

void main() {
  testWidgets('buggy: setState during build is reported', (tester) async {
    final errors = await collectFlutterErrors(
      tester,
      () => tester.pumpWidget(const MaterialApp(home: Scaffold(body: CartCountBuggy()))),
    );
    expect(errors.join(), contains('called during build'));
  });

  testWidgets('fixed: no errors, count shown', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: CartCountFixed())));
    expect(tester.takeException(), isNull);
    expect(find.text('Items: 3'), findsOneWidget);
  });
}
