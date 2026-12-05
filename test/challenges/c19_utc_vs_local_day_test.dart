import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c19_utc_vs_local_day/buggy.dart';
import 'package:machine_round/challenges/c19_utc_vs_local_day/fixed.dart';

const ist = Duration(hours: 5, minutes: 30);

void main() {
  test('buggy: a 01:30 IST payment lands on the previous day', () {
    expect(statementDayBuggy(kPaymentAtUtc, localOffset: ist), 4);
  });

  test('fixed: grouped under the local day', () {
    expect(statementDayFixed(kPaymentAtUtc, localOffset: ist), 5);
    expect(statementDayFixed(kPaymentAtUtc, localOffset: Duration.zero), 4); // a UTC user
  });
}
