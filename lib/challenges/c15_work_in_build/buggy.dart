import 'package:flutter/material.dart';

import 'shared.dart';

/// SLOW: "typing in the note field lags". The 5,000-row filter + sort runs
/// inside build(), so it runs on EVERY rebuild, including rebuilds caused by
/// unrelated state (the note text, a theme change, the keyboard opening).
class TopSpendsBuggy extends StatefulWidget {
  const TopSpendsBuggy({super.key});

  @override
  State<TopSpendsBuggy> createState() => _TopSpendsBuggyState();
}

class _TopSpendsBuggyState extends State<TopSpendsBuggy> {
  String query = '';
  String note = '';

  @override
  Widget build(BuildContext context) {
    final top = topSpends(kTxns, query); // runs every build
    return Column(
      children: [
        TextField(
          key: const Key('note'),
          decoration: const InputDecoration(labelText: 'Note (unrelated)'),
          onChanged: (v) => setState(() => note = v),
        ),
        Expanded(
          child: ListView(
            children: [
              for (final t in top)
                ListTile(title: Text(t.merchant), trailing: Text('${t.amountPaise}')),
            ],
          ),
        ),
      ],
    );
  }
}
