import 'package:flutter/material.dart';

/// BUG: "setState() or markNeedsBuild() called during build". The list
/// reports its item count to the parent FROM ITS build method; the parent
/// calls setState while Flutter is still building the frame.
class CartCountBuggy extends StatefulWidget {
  const CartCountBuggy({super.key});

  @override
  State<CartCountBuggy> createState() => _CartCountBuggyState();
}

class _CartCountBuggyState extends State<CartCountBuggy> {
  int count = 0;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text('Items: $count'),
      Expanded(child: _CartList(onCount: (n) => setState(() => count = n))),
    ],
  );
}

class _CartList extends StatelessWidget {
  const _CartList({required this.onCount});
  final ValueChanged<int> onCount;
  static const items = ['Shoes', 'Socks', 'Cap'];

  @override
  Widget build(BuildContext context) {
    onCount(items.length); // setState on the parent during build
    return ListView(children: [for (final i in items) ListTile(title: Text(i))]);
  }
}
