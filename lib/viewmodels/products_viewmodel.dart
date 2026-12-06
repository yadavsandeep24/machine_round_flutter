import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/product_service.dart';

class ProductsViewModel extends ChangeNotifier {
  ProductsViewModel({ProductService? service}) : _service = service ?? ProductService();

  final ProductService _service;

  List<Product> products = [];
  bool isLoading = false;
  String? error;

  Future<void> loadProducts() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      products = await _service.fetchProducts();
    } catch (e) {
      error = 'Something went wrong. Please try again.';
    }

    isLoading = false;
    notifyListeners();
  }
}
