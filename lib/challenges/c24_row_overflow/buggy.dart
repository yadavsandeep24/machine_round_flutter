import 'package:flutter/material.dart';

const kLongMerchant = 'Sri Venkateswara Super Market and General Stores, Koramangala 5th Block';

/// BUG: yellow-black stripes and "A RenderFlex overflowed by N pixels on the
/// right". A Row gives its children unlimited width; a long Text wants it all.
class TxnRowBuggy extends StatelessWidget {
  const TxnRowBuggy({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(16),
    child: Row(
      children: [
        Icon(Icons.store),
        SizedBox(width: 12),
        Text(kLongMerchant),
        SizedBox(width: 12),
        Text('−₹1,250.00'),
      ],
    ),
  );
}
