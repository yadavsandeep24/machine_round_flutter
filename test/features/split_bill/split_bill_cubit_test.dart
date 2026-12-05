import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/features/split_bill/data/sample_bill.dart';
import 'package:machine_round/features/split_bill/domain/split_calculator.dart';
import 'package:machine_round/features/split_bill/presentation/split_bill_cubit.dart';

void main() {
  SplitBillCubit build() => SplitBillCubit(sampleTotal, sampleParticipants);

  test('initial state comes from the `this :` initializer list', () {
    final state = build().state;
    expect(state.total, sampleTotal);
    expect(state.people, sampleParticipants);
    expect(state.mode, SplitMode.equal, reason: 'default value in the header');
    expect(state.allocated, sampleTotal);
  });

  blocTest<SplitBillCubit, SplitState>(
    'switching mode re-splits by shares',
    build: build,
    act: (cubit) => cubit
      ..selectMode(SplitMode.shares)
      ..selectMode(SplitMode.shares),
    expect: () => [
      isA<SplitState>().having(
        (s) => s.owed.values.map((m) => m.paise),
        'owed',
        [249950, 124975, 124975],
      ),
    ],
  );

  blocTest<SplitBillCubit, SplitState>(
    'adds a share, and never goes below one share',
    build: build,
    seed: () => build().state.copyWith(mode: SplitMode.shares),
    act: (cubit) => cubit
      ..addShare('ben')
      ..removeShare('chen')
      ..removeShare('unknown'),
    expect: () => [
      isA<SplitState>()
          .having((s) => s.people[1].shares, 'ben shares', 2)
          .having((s) => s.owed.values.map((m) => m.paise), 'owed', [
            199960,
            199960,
            99980,
          ])
          .having((s) => s.allocated, 'allocated', sampleTotal),
    ],
  );
}
