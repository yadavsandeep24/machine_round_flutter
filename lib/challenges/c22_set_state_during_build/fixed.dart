import 'package:flutter/material.dart';

/// FIX: build() must not change state. Lift the data up so the parent
/// already knows it (best), or change state in response to an EVENT. If you
/// truly must react to a layout result, defer with
/// `WidgetsBinding.instance.addPostFrameCallback` and only when it changed.
class CartCountFixed extends StatelessWidget {
  const CartCountFixed({super.key});

  static const items = ['Shoes', 'Socks', 'Cap'];

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text('Items: ${items.length}'),
      Expanded(
        child: ListView(children: [for (final i in items) ListTile(title: Text(i))]),
      ),
    ],
  );
}
