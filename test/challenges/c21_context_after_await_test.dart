import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c21_context_after_await/buggy.dart';
import 'package:machine_round/challenges/c21_context_after_await/fixed.dart';

void main() {
  testWidgets('buggy: using context after the user left throws', (tester) async {
    final response = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SaveProfileBuggy(save: () => response.future)),
      ),
    );
    await tester.tap(find.text('Save'));
    final pending = tester.state<SaveProfileBuggyState>(find.byType(SaveProfileBuggy)).pending!;
    final failed = expectLater(pending, throwsA(isA<FlutterError>()));
    await tester.pumpWidget(const SizedBox()); // user went back
    response.complete();
    await failed;
  });

  testWidgets('fixed: the late result is ignored', (tester) async {
    final response = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SaveProfileFixed(save: () => response.future)),
      ),
    );
    await tester.tap(find.text('Save'));
    final pending = tester.state<SaveProfileFixedState>(find.byType(SaveProfileFixed)).pending!;
    await tester.pumpWidget(const SizedBox());
    response.complete();
    await expectLater(pending, completes);
  });

  testWidgets('fixed: shows Saved when the user stays', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SaveProfileFixed(save: () async {})),
      ),
    );
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);
  });
}
