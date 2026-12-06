import '../../../core/result/result.dart';
import 'product.dart';

/// What the UI layer needs. The view models depend on this interface,
/// so tests swap in a fake without touching Dio.
abstract interface class ProductRepository {
  Future<Result<List<Product>>> getProducts();

  Future<Result<Product>> getProduct(int id);
}
