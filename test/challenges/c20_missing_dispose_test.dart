import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c20_missing_dispose/buggy.dart';
import 'package:machine_round/challenges/c20_missing_dispose/fixed.dart';
import 'package:machine_round/challenges/c20_missing_dispose/shared.dart';

Future<int> liveAfterThreeVisits(WidgetTester tester, Widget sheet) async {
  TrackedController.live = 0;
  for (var i = 0; i < 3; i++) {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: sheet)));
    await tester.pumpWidget(const SizedBox()); // close the sheet
  }
  return TrackedController.live;
}

void main() {
  testWidgets('buggy: every visit leaks a controller', (tester) async {
    expect(await liveAfterThreeVisits(tester, const OtpSheetBuggy()), 3);
  });

  testWidgets('fixed: nothing left alive', (tester) async {
    expect(await liveAfterThreeVisits(tester, const OtpSheetFixed()), 0);
  });
}
