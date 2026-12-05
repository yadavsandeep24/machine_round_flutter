import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c12_future_wait_fail_fast/buggy.dart';
import 'package:machine_round/challenges/c12_future_wait_fail_fast/fixed.dart';
import 'package:machine_round/challenges/c12_future_wait_fail_fast/shared.dart';

void main() {
  test('buggy: one failing section fails the whole dashboard', () async {
    await expectLater(loadDashboardBuggy(), throwsException);
  });

  test('fixed: the other sections still load; only Offers shows an error', () async {
    final sections = await loadDashboardFixed();
    expect(sections.map((s) => s.runtimeType), [SectionData, SectionError, SectionData]);
    expect((sections[0] as SectionData).value, '₹12,450');
  });
}
