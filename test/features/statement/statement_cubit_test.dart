import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/features/statement/data/sample_transactions.dart';
import 'package:machine_round/features/statement/domain/transaction.dart';
import 'package:machine_round/features/statement/presentation/statement_cubit.dart';

void main() {
  group('formatInr', () {
    test('uses Indian digit grouping', () {
      expect(formatInr(0), '₹0.00');
      expect(formatInr(29900), '₹299.00');
      expect(formatInr(189950), '₹1,899.50');
      expect(formatInr(18500000), '₹1,85,000.00');
      expect(formatInr(1234567800), '₹1,23,45,678.00');
      expect(formatInr(-245000), '-₹2,450.00');
    });
  });

  group('StatementCubit', () {
    test('starts on All with every row and a net summary', () {
      final state = StatementCubit(sampleTransactions).state;
      expect(state.filter, StatementFilter.all);
      expect(state.visible, hasLength(5));
      expect(state.summary, '5 transactions, net ₹1,83,850.50');
    });

    blocTest<StatementCubit, StatementState>(
      'filters debits and credits',
      build: () => StatementCubit(sampleTransactions),
      act: (cubit) => cubit
        ..select(StatementFilter.debits)
        ..select(StatementFilter.credits),
      expect: () => [
        isA<StatementState>()
            .having((s) => s.visible.map((t) => t.id), 'ids', [
              't2',
              't3',
              't5',
            ])
            .having((s) => s.summary, 'summary', '3 debits, net -₹4,648.50'),
        isA<StatementState>().having(
          (s) => s.summary,
          'summary',
          '2 credits, net ₹1,88,499.00',
        ),
      ],
    );

    blocTest<StatementCubit, StatementState>(
      'selecting the current filter emits nothing',
      build: () => StatementCubit(sampleTransactions),
      act: (cubit) => cubit.select(StatementFilter.all),
      expect: () => <StatementState>[],
    );
  });
}
