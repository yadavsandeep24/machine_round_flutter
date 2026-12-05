import 'money.dart';
import 'participant.dart';

/// Enum with a primary constructor: `(final String label)` in the header
/// replaces `const SplitMode(this.label); final String label;`.
/// Enum constructors are always const, so no `const` keyword is needed.
enum SplitMode(final String label) {
  equal('Equal'),
  shares('By shares'),
}

/// Splits [total] across [people] so the parts always add up to the total.
///
/// Each person gets the floor of their exact share. The paise left over go
/// one each to the people with the largest fractional remainder (ties go to
/// the earlier person). This is the "largest remainder" method that banks use
/// so no paisa is created or lost.
Map<String, Money> splitBill(
  Money total,
  List<Participant> people,
  SplitMode mode,
) {
  if (people.isEmpty) return const {};
  final weights = [
    for (final p in people) mode == SplitMode.equal ? 1 : p.shares,
  ];
  final totalWeight = weights.fold(0, (a, b) => a + b);

  final base = <int>[];
  final remainders = <int>[];
  for (final w in weights) {
    final exact = total.paise * w;
    base.add(exact ~/ totalWeight);
    remainders.add(exact % totalWeight);
  }

  var leftover = total.paise - base.fold(0, (a, b) => a + b);
  final order = List.generate(people.length, (i) => i)
    ..sort((a, b) {
      final byRemainder = remainders[b].compareTo(remainders[a]);
      return byRemainder != 0 ? byRemainder : a.compareTo(b);
    });
  for (final i in order) {
    if (leftover == 0) break;
    base[i] += 1;
    leftover -= 1;
  }

  return {for (var i = 0; i < people.length; i++) people[i].id: Money(base[i])};
}
