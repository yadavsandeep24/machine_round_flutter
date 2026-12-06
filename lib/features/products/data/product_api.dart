import 'package:dio/dio.dart';

import '../domain/product.dart';

const String kProductsBaseUrl = 'https://dummyjson.com/';

/// Raw network calls only. No error handling here: the repository wraps
/// every call in `safeCall`.
class ProductApi {
  ProductApi(this._dio);

  final Dio _dio;

  /// dummyjson wraps the list: `{ "products": [...], "total", "skip", "limit" }`.
  Future<List<Product>> fetchProducts({int limit = 30}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'products',
      queryParameters: {'limit': limit},
    );
    final list = response.data?['products'] as List<dynamic>? ?? const [];
    return list.cast<Map<String, dynamic>>().map(Product.fromJson).toList();
  }

  Future<Product> fetchProduct(int id) async {
    final response = await _dio.get<Map<String, dynamic>>('products/$id');
    final data = response.data;
    if (data == null) throw const FormatException('Empty product response');
    return Product.fromJson(data);
  }
}
