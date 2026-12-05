import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:machine_round/features/split_bill/presentation/split_bill_page.dart';

void main() {
  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplitBillPage()));
  }

  String owedText(WidgetTester tester, String id) =>
      tester.widget<Text>(find.byKey(Key('owed-$id'))).data!;

  testWidgets('equal split shows each amount and the total check', (
    tester,
  ) async {
    await pumpPage(tester);
    expect(find.text('₹4,999.00'), findsOneWidget);
    expect(owedText(tester, 'asha'), '₹1,666.34');
    expect(owedText(tester, 'ben'), '₹1,666.33');
    expect(owedText(tester, 'chen'), '₹1,666.33');
    expect(find.text('Allocated ₹4,999.00 of ₹4,999.00'), findsOneWidget);
    expect(find.byTooltip('Add a share to Ben'), findsNothing);
  });

  testWidgets('share mode shows steppers and re-splits on tap', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.text('By shares'));
    await tester.pump();
    expect(owedText(tester, 'asha'), '₹2,499.50');
    expect(find.text('2 shares'), findsOneWidget);

    await tester.tap(find.byTooltip('Add a share to Ben'));
    await tester.pump();
    expect(owedText(tester, 'asha'), '₹1,999.60');
    expect(owedText(tester, 'ben'), '₹1,999.60');
    expect(owedText(tester, 'chen'), '₹999.80');

    final removeChen = tester.widget<IconButton>(
      find.byKey(const Key('remove-chen')),
    );
    expect(removeChen.onPressed, isNull, reason: 'cannot go below one share');
  });
}
