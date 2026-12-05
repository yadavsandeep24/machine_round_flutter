import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c17_global_key_in_build/buggy.dart';
import 'package:machine_round/challenges/c17_global_key_in_build/fixed.dart';

Future<String> amountAfterFeeUpdate(WidgetTester tester, Widget w) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: w)));
  await tester.enterText(find.byType(TextFormField), '2500');
  await tester.tap(find.text('Recalculate fee'));
  await tester.pump();
  return tester.widget<EditableText>(find.byType(EditableText)).controller.text;
}

void main() {
  testWidgets('buggy: the typed amount is wiped by the rebuild', (tester) async {
    expect(await amountAfterFeeUpdate(tester, const TransferFormBuggy()), isEmpty);
  });

  testWidgets('fixed: the typed amount survives', (tester) async {
    expect(await amountAfterFeeUpdate(tester, const TransferFormFixed()), '2500');
  });
}
