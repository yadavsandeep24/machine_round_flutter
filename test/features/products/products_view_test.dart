import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/core/error/app_exception.dart';
import 'package:machine_round/core/result/result.dart';
import 'package:machine_round/features/products/presentation/list/products_page.dart';
import 'package:machine_round/features/products/presentation/list/products_viewmodel.dart';

import 'fake_product_repository.dart';

void main() {
  late FakeProductRepository repo;
  late ProductsViewModel vm;

  setUp(() {
    repo = FakeProductRepository();
    vm = ProductsViewModel(repo);
  });

  tearDown(() => vm.dispose());

  Future<void> pumpView(WidgetTester tester) =>
      tester.pumpWidget(MaterialApp(home: ProductsView(viewModel: vm)));

  testWidgets('shows a spinner, then the list', (tester) async {
    repo
      ..gate = Completer<void>()
      ..productsResults.add(Success([fakeProduct(1), fakeProduct(2)]));
    unawaited(vm.load());
    await pumpView(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repo.gate!.complete();
    await tester.pumpAndSettle();

    expect(find.text('Product 1'), findsOneWidget);
    expect(find.text('Product 2'), findsOneWidget);
  });

  testWidgets('shows the error with Retry, and Retry loads the list', (tester) async {
    repo.productsResults
      ..add(const Failure(NoInternetException()))
      ..add(Success([fakeProduct(1)]));
    await vm.load();
    await pumpView(tester);

    expect(find.text(const NoInternetException().userMessage), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Product 1'), findsOneWidget);
  });

  testWidgets('shows the empty state for an empty list', (tester) async {
    repo.productsResults.add(const Success([]));
    await vm.load();
    await pumpView(tester);

    expect(find.text('No products found'), findsOneWidget);
  });
}
