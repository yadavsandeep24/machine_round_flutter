import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../services/product_service.dart';
import '../viewmodels/products_viewmodel.dart';

final getIt = GetIt.instance;

/// Called once in main() before runApp.
void setupLocator() {
  // One shared HTTP client and service for the whole app.
  getIt.registerLazySingleton<Dio>(
    () => Dio(BaseOptions(baseUrl: 'https://dummyjson.com/')),
  );
  getIt.registerLazySingleton<ProductService>(() => ProductService(getIt<Dio>()));

  // Factory: every screen gets a fresh view model, and disposes it itself.
  getIt.registerFactory<ProductsViewModel>(() => ProductsViewModel(getIt<ProductService>()));
}
