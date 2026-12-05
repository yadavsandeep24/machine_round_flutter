import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c26_double_submit/buggy.dart';
import 'package:machine_round/challenges/c26_double_submit/fixed.dart';

Future<int> paymentsAfterDoubleTap(
  WidgetTester tester,
  Widget Function(Future<void> Function()) build,
) async {
  var calls = 0;
  final slowNetwork = Completer<void>();
  Future<void> pay() {
    calls++;
    return slowNetwork.future;
  }

  await tester.pumpWidget(MaterialApp(home: Scaffold(body: build(pay))));
  await tester.tap(find.byType(FilledButton));
  await tester.pump();
  await tester.tap(find.byType(FilledButton), warnIfMissed: false);
  await tester.pump();
  slowNetwork.complete();
  await tester.pump();
  return calls;
}

void main() {
  testWidgets('buggy: two taps send two payments', (tester) async {
    expect(await paymentsAfterDoubleTap(tester, (pay) => PayButtonBuggy(pay: pay)), 2);
  });

  testWidgets('fixed: the second tap is ignored while paying', (tester) async {
    expect(await paymentsAfterDoubleTap(tester, (pay) => PayButtonFixed(pay: pay)), 1);
  });
}
