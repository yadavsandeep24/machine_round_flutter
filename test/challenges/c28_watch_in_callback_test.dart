import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c28_watch_in_callback/buggy.dart';
import 'package:machine_round/challenges/c28_watch_in_callback/fixed.dart';

void main() {
  testWidgets('buggy: context.watch inside onPressed throws', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: CounterBuggy())));
    await tester.tap(find.text('+'));
    expect(tester.takeException(), isNotNull);
    await tester.pump();
    expect(find.text('Count: 0'), findsOneWidget);
  });

  testWidgets('fixed: context.read in the callback increments', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: CounterFixed())));
    await tester.tap(find.text('+'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Count: 1'), findsOneWidget);
  });
}
