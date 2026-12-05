import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c23_inherited_in_init_state/buggy.dart';
import 'package:machine_round/challenges/c23_inherited_in_init_state/fixed.dart';

import '_errors.dart';

void main() {
  testWidgets('buggy: MediaQuery.of in initState is an error', (tester) async {
    final errors = await collectFlutterErrors(
      tester,
      () => tester.pumpWidget(const MaterialApp(home: Scaffold(body: HeaderBuggy()))),
    );
    expect(errors.join(), contains('before'));
    expect(errors.join(), contains('initState() completed'));
  });

  testWidgets('fixed: read in didChangeDependencies and follows changes', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 90);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: Material(child: HeaderFixed())));
    expect(find.text('Top inset: 30.0'), findsOneWidget); // 90 physical px / DPR 3
  });
}
