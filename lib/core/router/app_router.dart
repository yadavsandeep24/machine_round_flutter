import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/products/domain/product.dart';
import '../../features/products/presentation/detail/product_detail_page.dart';
import '../../features/products/presentation/list/products_page.dart';
import '../ui/widgets/state_views.dart';

abstract final class Routes {
  static const home = '/';
  static const productDetailPattern = '/products/:id';

  static String productDetail(int id) => '/products/$id';
}

GoRouter buildRouter() => GoRouter(
  initialLocation: Routes.home,
  routes: [
    GoRoute(path: Routes.home, builder: (context, state) => const ProductsPage()),
    GoRoute(
      path: Routes.productDetailPattern,
      builder: (context, state) {
        // Deep links can carry anything: never `int.parse` a path param.
        final id = int.tryParse(state.pathParameters['id'] ?? '');
        if (id == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyView(message: 'Invalid product link', icon: Icons.link_off),
          );
        }
        final extra = state.extra;
        return ProductDetailPage(id: id, initial: extra is Product ? extra : null);
      },
    ),
  ],
);
