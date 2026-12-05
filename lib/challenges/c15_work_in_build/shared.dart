import 'package:flutter/foundation.dart';

class Txn {
  const Txn(this.id, this.amountPaise, this.merchant);
  final int id;
  final int amountPaise;
  final String merchant;
}

final kTxns = [for (var i = 0; i < 5000; i++) Txn(i, (i * 7919) % 100000, 'Merchant ${i % 50}')];

/// Counts how often the expensive sort runs (debug only, for the tests).
class SortCounter {
  @visibleForTesting
  static int runs = 0;
}

List<Txn> topSpends(List<Txn> txns, String query) {
  if (kDebugMode) SortCounter.runs++;
  final q = query.toLowerCase();
  return (txns.where((t) => t.merchant.toLowerCase().contains(q)).toList()
        ..sort((a, b) => b.amountPaise.compareTo(a.amountPaise)))
      .take(20)
      .toList();
}
