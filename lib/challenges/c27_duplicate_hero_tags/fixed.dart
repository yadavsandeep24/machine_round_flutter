import 'package:flutter/material.dart';

/// FIX: tags must be unique within a route and must MATCH between the two
/// routes: derive them from the data id (`'product-$id'`). Watch out for two
/// lists on one page showing the same product (prefix with the section).
class ProductListFixed extends StatelessWidget {
  const ProductListFixed({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      for (var id = 1; id <= 3; id++)
        ListTile(
          leading: Hero(tag: 'product-$id', child: const Icon(Icons.shopping_bag, size: 40)),
          title: Text('Product $id'),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => Scaffold(
                appBar: AppBar(title: Text('Product $id')),
                body: Center(
                  child: Hero(tag: 'product-$id', child: const Icon(Icons.shopping_bag, size: 160)),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
