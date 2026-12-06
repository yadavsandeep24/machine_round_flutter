import 'package:flutter/material.dart';

import '../models/product.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(product.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Image.network(
              product.thumbnail,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, size: 64),
            ),
          ),
          const SizedBox(height: 16),
          Text(product.title, style: textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('\$${product.price.toStringAsFixed(2)}', style: textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text('⭐ ${product.rating}'),
          const SizedBox(height: 16),
          Text(product.description, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}
