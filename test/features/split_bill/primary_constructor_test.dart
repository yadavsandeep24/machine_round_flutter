import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/features/split_bill/domain/legacy_participant.dart';
import 'package:machine_round/features/split_bill/domain/money.dart';
import 'package:machine_round/features/split_bill/domain/participant.dart';
import 'package:machine_round/features/split_bill/domain/split_calculator.dart';

void main() {
  group('primary constructor vs classic constructor', () {
    const json = {'id': 'asha', 'name': 'Asha', 'shares': 2};

    test('both forms expose the same fields and defaults', () {
      const after = Participant('ben', 'Ben');
      const before = LegacyParticipant('ben', 'Ben');
      expect(after.shares, 1);
      expect(before.shares, 1);
      expect(after.props, before.props);
    });

    test('concise `factory fromJson` matches `factory X.fromJson`', () {
      final after = Participant.fromJson(json);
      final before = LegacyParticipant.fromJson(json);
      expect(after.props, ['asha', 'Asha', 2]);
      expect(after.props, before.props);
      expect(Participant.fromJson(const {'id': 'c', 'name': 'C'}).shares, 1);
    });

    test('const primary constructors canonicalise like classic ones', () {
      expect(identical(const Money(100), const Money(100)), isTrue);
      expect(
        identical(const Participant('a', 'A'), const Participant('a', 'A')),
        isTrue,
      );
    });

    test('the `this :` assert runs for primary constructors', () {
      expect(() => Money(-1), throwsA(isA<AssertionError>()));
      expect(
        () => Participant('a', 'A', shares: 0),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => LegacyParticipant('a', 'A', shares: 0),
        throwsA(isA<AssertionError>()),
      );
    });

    test('enum primary constructor declares the label field', () {
      expect(SplitMode.values.map((m) => m.label), ['Equal', 'By shares']);
    });
  });

  group('Money.format', () {
    test('uses Indian digit grouping', () {
      expect(Money.zero.format(), '₹0.00');
      expect(const Money(29900).format(), '₹299.00');
      expect(const Money(499900).format(), '₹4,999.00');
      expect(const Money(18500000).format(), '₹1,85,000.00');
      expect(const Money(1234567805).format(), '₹1,23,45,678.05');
    });
  });

  group('splitBill', () {
    const people = [
      Participant('a', 'A', shares: 2),
      Participant('b', 'B'),
      Participant('c', 'C'),
    ];

    test('equal split gives the leftover paisa to the earliest person', () {
      final owed = splitBill(const Money(499900), people, SplitMode.equal);
      expect(owed.values.map((m) => m.paise), [166634, 166633, 166633]);
    });

    test('share split weights by shares', () {
      final owed = splitBill(const Money(499900), people, SplitMode.shares);
      expect(owed.values.map((m) => m.paise), [249950, 124975, 124975]);
    });

    test('parts always add up to the total', () {
      for (final total in [1, 2, 99, 100, 101, 499901, 1000003]) {
        for (final mode in SplitMode.values) {
          final sum = splitBill(
            Money(total),
            people,
            mode,
          ).values.fold(0, (a, m) => a + m.paise);
          expect(sum, total, reason: 'total=$total mode=$mode');
        }
      }
    });

    test('no people means no parts', () {
      expect(splitBill(const Money(100), const [], SplitMode.equal), isEmpty);
    });
  });
}
