import 'package:dio/dio.dart';

import '../../core/di/injector.dart';
import '../../core/network/dio_client.dart';
import 'data/product_api.dart';
import 'data/product_repository_impl.dart';
import 'domain/product_repository.dart';

/// dummyjson has a different base URL from the core Dio, so this feature
/// registers its own named Dio instead of changing `kBaseUrl` for everyone.
void registerProductsModule() {
  sl
    ..registerLazySingleton<Dio>(
      () => buildDio(baseUrl: kProductsBaseUrl),
      instanceName: 'products',
    )
    ..registerLazySingleton<ProductApi>(() => ProductApi(sl<Dio>(instanceName: 'products')))
    ..registerLazySingleton<ProductRepository>(() => ProductRepositoryImpl(sl()));
}
