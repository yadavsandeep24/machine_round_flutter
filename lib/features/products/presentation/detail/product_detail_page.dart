import 'package:flutter/material.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/ui/widgets/state_views.dart';
import '../../domain/product.dart';
import '../widgets/product_widgets.dart';
import 'product_detail_viewmodel.dart';

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({required this.id, this.initial, super.key});

  final int id;
  final Product? initial;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late final ProductDetailViewModel _viewModel = ProductDetailViewModel(
    sl(),
    id: widget.id,
    initial: widget.initial,
  )..init();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ProductDetailView(viewModel: _viewModel);
}

class ProductDetailView extends StatelessWidget {
  const ProductDetailView({required this.viewModel, super.key});

  final ProductDetailViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final state = viewModel.state;
        return Scaffold(
          appBar: AppBar(
            title: Text(state is ProductDetailLoaded ? state.product.title : 'Product'),
          ),
          body: switch (state) {
            ProductDetailLoading() => const LoadingView(),
            ProductDetailError(:final message) => ErrorView(
              message: message,
              onRetry: viewModel.load,
            ),
            ProductDetailLoaded(:final product) => _ProductDetailBody(product: product),
          },
        );
      },
    );
  }
}

class _ProductDetailBody extends StatelessWidget {
  const _ProductDetailBody({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gallery = product.images.isNotEmpty ? product.images : [product.thumbnail];

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        AspectRatio(
          aspectRatio: 1.2,
          child: PageView.builder(
            itemCount: gallery.length,
            itemBuilder: (context, index) {
              final image = ProductImage(url: gallery[index], fit: BoxFit.contain);
              // Hero only on the first image so it matches the list thumbnail.
              return index == 0 ? Hero(tag: 'product-${product.id}', child: image) : image;
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(product.title, style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                [if (product.brand != null) product.brand!, product.category].join(' · '),
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
              ),
              const SizedBox(height: 12),
              PriceText(product: product, large: true),
              const SizedBox(height: 12),
              Row(
                children: [
                  RatingRow(rating: product.rating),
                  const SizedBox(width: 12),
                  Chip(
                    label: Text(product.inStock ? 'In stock (${product.stock})' : 'Out of stock'),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Description', style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(product.description, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
