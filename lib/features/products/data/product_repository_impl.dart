import '../../../core/network/safe_call.dart';
import '../../../core/result/result.dart';
import '../domain/product.dart';
import '../domain/product_repository.dart';
import 'product_api.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._api);

  final ProductApi _api;

  @override
  Future<Result<List<Product>>> getProducts() => safeCall(_api.fetchProducts);

  @override
  Future<Result<Product>> getProduct(int id) => safeCall(() => _api.fetchProduct(id));
}
