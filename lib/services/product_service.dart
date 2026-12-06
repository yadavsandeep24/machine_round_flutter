import 'package:dio/dio.dart';

import '../models/product.dart';

class ProductService {
  ProductService(this._dio);

  final Dio _dio;

  /// Response shape: { "products": [ {...}, {...} ], "total": 194, ... }
  Future<List<Product>> fetchProducts() async {
    final response = await _dio.get<Map<String, dynamic>>('products');
    final list = response.data?['products'] as List<dynamic>? ?? [];
    return list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }
}
