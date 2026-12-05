import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c27_duplicate_hero_tags/buggy.dart';
import 'package:machine_round/challenges/c27_duplicate_hero_tags/fixed.dart';

import '_errors.dart';

Future<List<String>> openProduct2(WidgetTester tester, Widget list) =>
    collectFlutterErrors(tester, () async {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: list)));
      await tester.tap(find.text('Product 2'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    });

void main() {
  testWidgets('buggy: duplicate Hero tags fail when the transition starts', (tester) async {
    final errors = await openProduct2(tester, const ProductListBuggy());
    expect(errors.join(), contains('multiple heroes that share the same tag'));
  });

  testWidgets('fixed: unique tags, the transition runs', (tester) async {
    final errors = await openProduct2(tester, const ProductListFixed());
    expect(errors, isEmpty);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Product 2'), findsOneWidget);
  });
}
