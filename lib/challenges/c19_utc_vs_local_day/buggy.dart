import 'package:flutter/material.dart';

/// Server timestamps are UTC ("...Z"). A payment made at 1:30 AM in India
/// (IST = UTC+5:30) is 20:00 the PREVIOUS day in UTC.
const kPaymentAtUtc = '2026-12-04T20:00:00Z'; // = 5 Dec 01:30 IST

/// BUG: "last night's payment shows under the wrong date". `DateTime.parse`
/// of a "Z" string gives a UTC DateTime, and `.day` reads the UTC day.
/// `localOffset` is passed in so the bug is testable on any machine.
int statementDayBuggy(String iso, {required Duration localOffset}) => DateTime.parse(iso).day;

class StatementDayBuggy extends StatelessWidget {
  const StatementDayBuggy({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      'Paid at 01:30 IST on 5 Dec\nGrouped under: ${statementDayBuggy(kPaymentAtUtc, localOffset: const Duration(hours: 5, minutes: 30))} Dec',
      textAlign: TextAlign.center,
    ),
  );
}
