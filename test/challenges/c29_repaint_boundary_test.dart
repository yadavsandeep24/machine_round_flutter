import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c29_repaint_boundary/buggy.dart';
import 'package:machine_round/challenges/c29_repaint_boundary/fixed.dart';
import 'package:machine_round/challenges/c29_repaint_boundary/shared.dart';

Future<int> chartPaintsDuring5Ticks(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: screen)));
  SpendChartPainter.paints = 0;
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  final paints = SpendChartPainter.paints;
  await tester.pumpWidget(const SizedBox()); // stop the timer
  return paints;
}

void main() {
  testWidgets('buggy: every clock tick repaints the chart', (tester) async {
    expect(await chartPaintsDuring5Ticks(tester, const StatementBuggy()), 5);
  });

  testWidgets('fixed: the RepaintBoundary isolates the clock', (tester) async {
    expect(await chartPaintsDuring5Ticks(tester, const StatementFixed()), 0);
  });
}
