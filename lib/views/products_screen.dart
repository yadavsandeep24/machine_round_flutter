import 'package:flutter/material.dart';

import '../di/locator.dart';
import '../viewmodels/products_viewmodel.dart';
import 'product_detail_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, this.viewModel});

  /// Tests pass a view model with a fake service.
  final ProductsViewModel? viewModel;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late final ProductsViewModel _vm = widget.viewModel ?? getIt<ProductsViewModel>();

  @override
  void initState() {
    super.initState();
    _vm.loadProducts();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          // 1. Loading
          if (_vm.isLoading && _vm.products.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Error
          if (_vm.error != null && _vm.products.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_vm.error!),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _vm.loadProducts,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // 3. Empty
          if (_vm.products.isEmpty) {
            return const Center(child: Text('No products found'));
          }

          // 4. Success
          return RefreshIndicator(
            onRefresh: _vm.loadProducts,
            child: ListView.builder(
              itemCount: _vm.products.length,
              itemBuilder: (context, index) {
                final product = _vm.products[index];
                return ListTile(
                  key: ValueKey(product.id),
                  leading: SizedBox(
                    width: 56,
                    height: 56,
                    child: Image.network(
                      product.thumbnail,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
                    ),
                  ),
                  title: Text(product.title),
                  subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
                  trailing: Text('⭐ ${product.rating}'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => ProductDetailScreen(product: product),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
