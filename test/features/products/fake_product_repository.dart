import 'dart:async';

import 'package:machine_round/core/error/app_exception.dart';
import 'package:machine_round/core/result/result.dart';
import 'package:machine_round/features/products/domain/product.dart';
import 'package:machine_round/features/products/domain/product_repository.dart';

Product fakeProduct(int id, {String? title}) => Product(
  id: id,
  title: title ?? 'Product $id',
  description: 'Description $id',
  price: 10.0 * id,
  category: 'test',
  rating: 4.5,
  stock: id,
);

/// In-memory repository. Queue results with [productsResults]; set [gate]
/// to hold a request open and test in-flight behaviour.
class FakeProductRepository implements ProductRepository {
  final List<Result<List<Product>>> productsResults = [];
  Result<Product>? productResult;
  Completer<void>? gate;
  int productsCalls = 0;
  int productCalls = 0;

  @override
  Future<Result<List<Product>>> getProducts() async {
    productsCalls++;
    await gate?.future;
    return productsResults.isNotEmpty
        ? productsResults.removeAt(0)
        : const Failure(UnknownException());
  }

  @override
  Future<Result<Product>> getProduct(int id) async {
    productCalls++;
    await gate?.future;
    return productResult ?? const Failure(NotFoundException());
  }
}
