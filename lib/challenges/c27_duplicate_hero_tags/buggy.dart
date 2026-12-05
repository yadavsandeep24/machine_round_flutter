import 'package:flutter/material.dart';

/// BUG: "There are multiple heroes that share the same tag within a subtree".
/// Every row uses the SAME Hero tag; the crash appears the moment a route
/// transition starts and Flutter tries to pair the heroes.
class ProductListBuggy extends StatelessWidget {
  const ProductListBuggy({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      for (var id = 1; id <= 3; id++)
        ListTile(
          leading: const Hero(tag: 'product-image', child: Icon(Icons.shopping_bag, size: 40)),
          title: Text('Product $id'),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => Scaffold(
                appBar: AppBar(title: Text('Product $id')),
                body: const Center(
                  child: Hero(tag: 'product-image', child: Icon(Icons.shopping_bag, size: 160)),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
