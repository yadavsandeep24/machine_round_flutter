import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/features/statement/presentation/statement_page.dart';

Widget _app(Widget child) => MaterialApp(home: child);

void main() {
  late SemanticsHandle semantics;
  setUp(() => semantics = SemanticsBinding.instance.ensureSemantics());
  tearDown(() => semantics.dispose());

  SemanticsData dataOf(WidgetTester tester, Key key) =>
      tester.getSemantics(find.byKey(key)).getSemanticsData();

  testWidgets('custom chips are exposed as a tab bar with selectable tabs', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const StatementPage()));

    expect(
      dataOf(tester, const Key('filter-tab-bar')).role,
      SemanticsRole.tabBar,
    );
    final all = dataOf(tester, const Key('filter-tab-all'));
    expect(all.role, SemanticsRole.tab);
    expect(all.hasFlag(SemanticsFlag.isSelected), isTrue);
    expect(all.hasAction(SemanticsAction.tap), isTrue);
    expect(
      dataOf(
        tester,
        const Key('filter-tab-debits'),
      ).hasFlag(SemanticsFlag.isSelected),
      isFalse,
    );
    expect(
      dataOf(tester, const Key('statement-panel')).role,
      SemanticsRole.tabPanel,
    );
  });

  testWidgets('the statement grid is a table of rows, headers and cells', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const StatementPage()));

    final table = tester.getSemantics(find.byKey(const Key('statement-table')));
    expect(table.role, SemanticsRole.table);

    final rows = <SemanticsNode>[];
    table.visitChildren((child) {
      rows.add(child);
      return true;
    });
    expect(rows, hasLength(6)); // header + 5 transactions
    expect(rows.every((row) => row.role == SemanticsRole.row), isTrue);

    List<SemanticsData> cellsOf(SemanticsNode row) {
      final cells = <SemanticsData>[];
      row.visitChildren((cell) {
        cells.add(cell.getSemanticsData());
        return true;
      });
      return cells;
    }

    final header = cellsOf(rows.first);
    expect(header.map((c) => c.role), everyElement(SemanticsRole.columnHeader));
    expect(header.map((c) => c.label), ['Date', 'Description', 'Amount']);

    final salary = cellsOf(rows[1]);
    expect(salary.map((c) => c.role), everyElement(SemanticsRole.cell));
    expect(salary.map((c) => c.label), ['27 Nov', 'Salary', '+₹1,85,000.00']);
  });

  testWidgets('tapping a tab filters rows and updates the status summary', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const StatementPage()));
    expect(
      dataOf(tester, const Key('statement-summary')).role,
      SemanticsRole.status,
    );
    expect(find.text('5 transactions, net ₹1,83,850.50'), findsOneWidget);

    await tester.tap(find.text('Debits'));
    await tester.pump();

    expect(find.text('3 debits, net -₹4,648.50'), findsOneWidget);
    expect(find.text('Salary'), findsNothing);
    expect(
      dataOf(
        tester,
        const Key('filter-tab-debits'),
      ).hasFlag(SemanticsFlag.isSelected),
      isTrue,
    );
    expect(tester.takeException(), isNull); // the debug role checks passed
  });

  testWidgets(
    'debug role checks catch a broken tree (a tab without a selected state)',
    (tester) async {
      await tester.pumpWidget(
        _app(
          Semantics(
            role: SemanticsRole.tabBar,
            container: true,
            explicitChildNodes: true,
            child: Semantics(
              role: SemanticsRole.tab,
              container: true,
              child: TextButton(onPressed: () {}, child: const Text('Oops')),
            ),
          ),
        ),
      );

      final error = tester.takeException();
      expect(error, isA<FlutterError>());
      expect(error.toString(), contains('A tab needs selected states'));
    },
  );
}
