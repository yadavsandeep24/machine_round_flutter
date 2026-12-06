import 'package:flutter/material.dart';

import '../../domain/product.dart';

/// Network image with a placeholder while loading and a fallback icon on
/// failure, so one broken URL never shows a red error box.
class ProductImage extends StatelessWidget {
  const ProductImage({required this.url, this.size, this.fit = BoxFit.cover, super.key});

  final String url;
  final double? size;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Icon(Icons.image_outlined, color: colors.outline),
    );
    if (url.isEmpty) return SizedBox.square(dimension: size, child: placeholder);

    return SizedBox.square(
      dimension: size,
      child: Image.network(
        url,
        fit: fit,
        // Decode at display size instead of full resolution: less memory.
        cacheWidth: size == null ? null : (size! * MediaQuery.devicePixelRatioOf(context)).round(),
        loadingBuilder: (context, child, progress) => progress == null ? child : placeholder,
        errorBuilder: (context, error, stackTrace) => placeholder,
      ),
    );
  }
}

class PriceText extends StatelessWidget {
  const PriceText({required this.product, this.large = false, super.key});

  final Product product;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final priceStyle = (large ? theme.textTheme.headlineSmall : theme.textTheme.titleMedium)
        ?.copyWith(fontWeight: FontWeight.bold);
    final hasDiscount = product.discountPercentage > 0;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        Text('\$${product.price.toStringAsFixed(2)}', style: priceStyle),
        if (hasDiscount) ...[
          Text(
            '\$${product.originalPrice.toStringAsFixed(2)}',
            style: theme.textTheme.bodySmall?.copyWith(
              decoration: TextDecoration.lineThrough,
              color: theme.colorScheme.outline,
            ),
          ),
          Text(
            '-${product.discountPercentage.toStringAsFixed(0)}%',
            style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.error),
          ),
        ],
      ],
    );
  }
}

class RatingRow extends StatelessWidget {
  const RatingRow({required this.rating, super.key});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 18, color: Colors.amber),
        const SizedBox(width: 2),
        Text(rating.toStringAsFixed(1), style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
