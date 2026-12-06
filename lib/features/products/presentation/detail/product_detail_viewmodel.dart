import 'package:flutter/foundation.dart';

import '../../../../core/result/result.dart';
import '../../domain/product.dart';
import '../../domain/product_repository.dart';

sealed class ProductDetailUiState {
  const ProductDetailUiState();
}

final class ProductDetailLoading extends ProductDetailUiState {
  const ProductDetailLoading();
}

final class ProductDetailLoaded extends ProductDetailUiState {
  const ProductDetailLoaded(this.product);
  final Product product;
}

final class ProductDetailError extends ProductDetailUiState {
  const ProductDetailError(this.message);
  final String message;
}

/// Opened from the list, the product arrives through go_router's `extra`
/// and shows instantly. Opened from a deep link (`/products/7`) there is no
/// `extra`, so it fetches by id.
class ProductDetailViewModel extends ChangeNotifier {
  ProductDetailViewModel(this._repository, {required this.id, Product? initial})
    : _state = initial != null ? ProductDetailLoaded(initial) : const ProductDetailLoading();

  final ProductRepository _repository;
  final int id;

  ProductDetailUiState _state;
  ProductDetailUiState get state => _state;

  bool _isFetching = false;
  bool _disposed = false;

  /// Call once from the page. Does nothing when `initial` was provided.
  Future<void> init() async {
    if (_state is ProductDetailLoaded) return;
    await load();
  }

  Future<void> load() async {
    if (_isFetching) return;
    _isFetching = true;
    _setState(const ProductDetailLoading());
    final result = await _repository.getProduct(id);
    _isFetching = false;
    if (_disposed) return;
    _setState(
      result.fold(ProductDetailLoaded.new, (error) => ProductDetailError(error.userMessage)),
    );
  }

  void _setState(ProductDetailUiState next) {
    _state = next;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
