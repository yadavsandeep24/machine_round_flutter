import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c25_keyboard_overflow/buggy.dart';
import 'package:machine_round/challenges/c25_keyboard_overflow/fixed.dart';

import '_errors.dart';

Future<List<String>> withKeyboardOpen(WidgetTester tester, Widget form) async {
  tester.view.physicalSize = const Size(1080, 1920); // 360×640 at DPR 3
  tester.view.devicePixelRatio = 3;
  tester.view.viewInsets = const FakeViewPadding(bottom: 900); // 300 pt keyboard
  addTearDown(tester.view.reset);
  return collectFlutterErrors(tester, () => tester.pumpWidget(MaterialApp(home: form)));
}

void main() {
  testWidgets('buggy: bottom overflow with the keyboard open', (tester) async {
    final errors = await withKeyboardOpen(tester, const AddressFormBuggy());
    expect(errors.join(), contains('overflowed'));
  });

  testWidgets('fixed: scrolls instead of overflowing', (tester) async {
    final errors = await withKeyboardOpen(tester, const AddressFormFixed());
    expect(errors, isEmpty);
    final formScroll = find
        .descendant(of: find.byType(SingleChildScrollView), matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(find.text('Save address'), 100, scrollable: formScroll);
    expect(find.text('Save address'), findsOneWidget);
  });
}
