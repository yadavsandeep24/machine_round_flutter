import 'package:flutter/foundation.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/result/result.dart';
import '../../domain/product.dart';
import '../../domain/product_repository.dart';

/// Every state the list screen can be in. The view `switch`es over it, so
/// the compiler refuses to build if a state is not handled.
sealed class ProductsUiState {
  const ProductsUiState();
}

final class ProductsLoading extends ProductsUiState {
  const ProductsLoading();
}

final class ProductsLoaded extends ProductsUiState {
  const ProductsLoaded(this.products);
  final List<Product> products;
}

final class ProductsError extends ProductsUiState {
  const ProductsError(this.message);
  final String message;
}

/// MVVM view model: plain `ChangeNotifier`, no Provider/Bloc needed.
/// The view rebuilds with `ListenableBuilder`.
class ProductsViewModel extends ChangeNotifier {
  ProductsViewModel(this._repository);

  final ProductRepository _repository;

  ProductsUiState _state = const ProductsLoading();
  ProductsUiState get state => _state;

  bool _isFetching = false;
  bool _disposed = false;

  /// First load, and Retry from the error screen. Shows the full-screen
  /// spinner.
  Future<void> load() async {
    if (_isFetching) return; // a double-tap on Retry must not fire twice
    _setState(const ProductsLoading());
    await _fetch(keepDataOnError: false);
  }

  /// Pull-to-refresh. Keeps the current list on screen; on failure the list
  /// stays and the error is returned so the view can show a SnackBar.
  Future<AppException?> refresh() async {
    if (_isFetching) return null;
    return _fetch(keepDataOnError: _state is ProductsLoaded);
  }

  Future<AppException?> _fetch({required bool keepDataOnError}) async {
    _isFetching = true;
    final result = await _repository.getProducts();
    _isFetching = false;
    if (_disposed) return null; // screen was closed while the request ran

    switch (result) {
      case Success(:final data):
        _setState(ProductsLoaded(data));
        return null;
      case Failure(:final error):
        if (!keepDataOnError) _setState(ProductsError(error.userMessage));
        return error;
    }
  }

  void _setState(ProductsUiState next) {
    _state = next;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
