import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/di/locator.dart';
import 'package:machine_round/models/product.dart';
import 'package:machine_round/services/product_service.dart';
import 'package:machine_round/viewmodels/products_viewmodel.dart';
import 'package:machine_round/views/products_screen.dart';

/// Returns whatever we queue up instead of calling the network.
class FakeProductService extends ProductService {
  FakeProductService() : super(Dio());

  final List<Object> responses = []; // a List<Product> or an Exception

  @override
  Future<List<Product>> fetchProducts() async {
    final next = responses.removeAt(0);
    if (next is Exception) throw next;
    return next as List<Product>;
  }
}

Product product(int id) => Product(
  id: id,
  title: 'Product $id',
  description: 'Description $id',
  price: 10,
  rating: 4.5,
  thumbnail: 'https://example.com/$id.png',
);

void main() {
  group('Product.fromJson', () {
    test('handles ints for doubles and missing fields', () {
      final p = Product.fromJson({'id': 1, 'price': 10});
      expect(p.price, 10.0);
      expect(p.title, '');
      expect(p.rating, 0);
    });
  });

  group('ProductsViewModel', () {
    test('success fills products', () async {
      final service = FakeProductService()..responses.add([product(1), product(2)]);
      final vm = ProductsViewModel(service);

      await vm.loadProducts();

      expect(vm.products, hasLength(2));
      expect(vm.isLoading, isFalse);
      expect(vm.error, isNull);
    });

    test('failure sets an error', () async {
      final service = FakeProductService()..responses.add(Exception('no internet'));
      final vm = ProductsViewModel(service);

      await vm.loadProducts();

      expect(vm.products, isEmpty);
      expect(vm.error, isNotNull);
      expect(vm.isLoading, isFalse);
    });
  });

  group('ProductsScreen', () {
    Future<void> pump(WidgetTester tester, FakeProductService service) async {
      await tester.pumpWidget(
        MaterialApp(home: ProductsScreen(viewModel: ProductsViewModel(service))),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows the list', (tester) async {
      final service = FakeProductService()..responses.add([product(1), product(2)]);
      await pump(tester, service);

      expect(find.text('Product 1'), findsOneWidget);
      expect(find.text('Product 2'), findsOneWidget);
    });

    testWidgets('shows error, and Retry loads the list', (tester) async {
      final service = FakeProductService()
        ..responses.add(Exception('no internet'))
        ..responses.add([product(1)]);
      await pump(tester, service);

      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Product 1'), findsOneWidget);
    });

    testWidgets('shows empty state', (tester) async {
      final service = FakeProductService()..responses.add(<Product>[]);
      await pump(tester, service);

      expect(find.text('No products found'), findsOneWidget);
    });

    testWidgets('tapping a product opens the detail screen', (tester) async {
      final service = FakeProductService()..responses.add([product(1)]);
      await pump(tester, service);

      await tester.tap(find.text('Product 1'));
      await tester.pumpAndSettle();

      expect(find.text('Description 1'), findsOneWidget);
    });
  });

  group('DI', () {
    tearDown(getIt.reset);

    testWidgets('the screen gets its view model from get_it', (tester) async {
      final service = FakeProductService()..responses.add([product(1)]);
      // Swap the real service for the fake, then build the screen with no arguments.
      getIt
        ..registerSingleton<ProductService>(service)
        ..registerFactory<ProductsViewModel>(() => ProductsViewModel(getIt<ProductService>()));

      await tester.pumpWidget(const MaterialApp(home: ProductsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Product 1'), findsOneWidget);
    });

    test('setupLocator registers everything', () {
      setupLocator();
      expect(getIt<ProductsViewModel>(), isA<ProductsViewModel>());
    });
  });
}
