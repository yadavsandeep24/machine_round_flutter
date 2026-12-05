import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c15_work_in_build/buggy.dart';
import 'package:machine_round/challenges/c15_work_in_build/fixed.dart';
import 'package:machine_round/challenges/c15_work_in_build/shared.dart';

Future<int> sortsWhileTypingANote(WidgetTester tester, Widget w) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: w)));
  SortCounter.runs = 0;
  for (final text in ['p', 'pa', 'pai', 'paid']) {
    await tester.enterText(find.byKey(const Key('note')), text);
    await tester.pump();
  }
  return SortCounter.runs;
}

void main() {
  testWidgets('buggy: the sort reruns on every unrelated keystroke', (tester) async {
    expect(await sortsWhileTypingANote(tester, const TopSpendsBuggy()), 4);
  });

  testWidgets('fixed: unrelated rebuilds do not re-sort', (tester) async {
    expect(await sortsWhileTypingANote(tester, const TopSpendsFixed()), 0);
  });
}
