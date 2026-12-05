import 'package:flutter/material.dart';

import 'buggy.dart' show kLongMerchant;

/// FIX: let the flexible child take the REMAINING width (`Expanded` or
/// `Flexible`) and decide what happens to extra text (`maxLines` +
/// `TextOverflow.ellipsis`). Fixed-size things (icon, amount) stay outside.
/// Test with long names, big font sizes (textScaler) and small screens.
class TxnRowFixed extends StatelessWidget {
  const TxnRowFixed({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(16),
    child: Row(
      children: [
        Icon(Icons.store),
        SizedBox(width: 12),
        Expanded(child: Text(kLongMerchant, maxLines: 1, overflow: TextOverflow.ellipsis)),
        SizedBox(width: 12),
        Text('−₹1,250.00'),
      ],
    ),
  );
}
