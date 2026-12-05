import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c11_stream_listened_twice/buggy.dart';
import 'package:machine_round/challenges/c11_stream_listened_twice/fixed.dart';

void main() {
  test('buggy: the second listener throws "already been listened to"', () {
    final controller = newPriceControllerBuggy();
    controller.stream.listen((_) {}); // first StreamBuilder
    expect(
      () => controller.stream.listen((_) {}), // second StreamBuilder
      throwsA(
        isA<StateError>().having((e) => e.message, 'message', contains('already been listened to')),
      ),
    );
    controller.close();
  });

  test('fixed: a broadcast stream accepts many listeners', () {
    final controller = newPriceControllerFixed();
    controller.stream.listen((_) {});
    expect(() => controller.stream.listen((_) {}), returnsNormally);
    controller.close();
  });

  testWidgets('fixed: both widgets receive every price', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: PriceTickerFixed())));
    tester.state<PriceTickerFixedState>(find.byType(PriceTickerFixed)).controller.add(42);
    await tester.pump();
    expect(find.text('Badge: 42'), findsOneWidget);
    expect(find.text('Price: 42'), findsOneWidget);
  });
}
