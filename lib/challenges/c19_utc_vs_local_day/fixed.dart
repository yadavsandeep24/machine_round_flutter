import 'package:flutter/material.dart';

import 'buggy.dart' show kPaymentAtUtc;

/// FIX: convert to the user's local time before taking the calendar day
/// (`dt.toLocal()` in the app; here the offset is injected so tests are
/// deterministic). Store and send UTC; convert only for display/grouping.
int statementDayFixed(String iso, {required Duration localOffset}) =>
    DateTime.parse(iso).toUtc().add(localOffset).day;

class StatementDayFixed extends StatelessWidget {
  const StatementDayFixed({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      'Paid at 01:30 IST on 5 Dec\nGrouped under: ${statementDayFixed(kPaymentAtUtc, localOffset: const Duration(hours: 5, minutes: 30))} Dec',
      textAlign: TextAlign.center,
    ),
  );
}
