import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c24_row_overflow/buggy.dart';
import 'package:machine_round/challenges/c24_row_overflow/fixed.dart';

import '_errors.dart';

Widget phone(Widget child) => MaterialApp(
  home: Scaffold(
    body: Center(child: SizedBox(width: 360, child: child)),
  ),
);

void main() {
  testWidgets('buggy: RenderFlex overflow on a phone-width row', (tester) async {
    final errors = await collectFlutterErrors(
      tester,
      () => tester.pumpWidget(phone(const TxnRowBuggy())),
    );
    expect(errors.join(), contains('A RenderFlex overflowed'));
  });

  testWidgets('fixed: fits, merchant ellipsised, amount fully visible', (tester) async {
    final errors = await collectFlutterErrors(
      tester,
      () => tester.pumpWidget(phone(const TxnRowFixed())),
    );
    expect(errors, isEmpty);
    expect(find.text('−₹1,250.00'), findsOneWidget);
  });
}
