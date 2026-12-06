import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/ui/widgets/state_views.dart';
import '../../domain/product.dart';
import '../widgets/product_widgets.dart';
import 'products_viewmodel.dart';

/// Page = owns the view model's lifecycle (create from DI, dispose).
/// View = stateless UI, pumped directly in tests with a fake view model.
class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  late final ProductsViewModel _viewModel = ProductsViewModel(sl())..load();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ProductsView(viewModel: _viewModel);
}

class ProductsView extends StatelessWidget {
  const ProductsView({required this.viewModel, super.key});

  final ProductsViewModel viewModel;

  Future<void> _onRefresh(BuildContext context) async {
    final error = await viewModel.refresh();
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.userMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      // Only this subtree rebuilds on notifyListeners, not the Scaffold.
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) => switch (viewModel.state) {
          ProductsLoading() => const LoadingView(),
          ProductsError(:final message) => ErrorView(message: message, onRetry: viewModel.load),
          ProductsLoaded(:final products) when products.isEmpty => RefreshIndicator(
            onRefresh: () => _onRefresh(context),
            // Scrollable so pull-to-refresh still works on an empty list.
            child: const CustomScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverFillRemaining(child: EmptyView(message: 'No products found')),
              ],
            ),
          ),
          ProductsLoaded(:final products) => RefreshIndicator(
            onRefresh: () => _onRefresh(context),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: products.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final product = products[index];
                return ProductTile(
                  key: ValueKey(product.id),
                  product: product,
                  onTap: () => context.push(Routes.productDetail(product.id), extra: product),
                );
              },
            ),
          ),
        },
      ),
    );
  }
}

class ProductTile extends StatelessWidget {
  const ProductTile({required this.product, required this.onTap, super.key});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Hero(
                tag: 'product-${product.id}',
                child: ProductImage(url: product.thumbnail, size: 72),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.brand ?? product.category,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(child: PriceText(product: product)),
                      RatingRow(rating: product.rating),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
