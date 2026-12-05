import 'package:flutter/material.dart';

import 'shared.dart';

/// FAST: compute derived data when its INPUTS change (here only `query`) and
/// keep the result; build() just reads it. In Bloc, compute it in the state
/// (or a memoised selector); for very large lists, move it to an isolate.
class TopSpendsFixed extends StatefulWidget {
  const TopSpendsFixed({super.key});

  @override
  State<TopSpendsFixed> createState() => _TopSpendsFixedState();
}

class _TopSpendsFixedState extends State<TopSpendsFixed> {
  String query = '';
  String note = '';
  late List<Txn> top = topSpends(kTxns, query);

  void setQuery(String q) => setState(() {
    query = q;
    top = topSpends(kTxns, query); // only when the input changes
  });

  @override
  Widget build(BuildContext context) => Column(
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
