import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/main.dart';

void main() {
  testWidgets('app renders its home', (tester) async {
    await tester.pumpWidget(const App(home: Text('home')));
    expect(find.text('home'), findsOneWidget);
  });
}
