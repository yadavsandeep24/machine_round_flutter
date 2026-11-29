import '../domain/transaction.dart';

final sampleTransactions = <Txn>[
  Txn(
    id: 't1',
    date: DateTime(2026, 11, 27),
    description: 'Salary',
    paise: 18500000,
    type: TxnType.credit,
  ),
  Txn(
    id: 't2',
    date: DateTime(2026, 11, 26),
    description: 'Electricity bill',
    paise: 245000,
    type: TxnType.debit,
  ),
  Txn(
    id: 't3',
    date: DateTime(2026, 11, 25),
    description: 'Grocery store',
    paise: 189950,
    type: TxnType.debit,
  ),
  Txn(
    id: 't4',
    date: DateTime(2026, 11, 24),
    description: 'Refund: headphones',
    paise: 349900,
    type: TxnType.credit,
  ),
  Txn(
    id: 't5',
    date: DateTime(2026, 11, 22),
    description: 'Mobile recharge',
    paise: 29900,
    type: TxnType.debit,
  ),
];
