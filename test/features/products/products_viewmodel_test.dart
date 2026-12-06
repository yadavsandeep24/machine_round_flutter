import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/core/error/app_exception.dart';
import 'package:machine_round/core/result/result.dart';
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

  test('starts in loading', () {
    expect(vm.state, isA<ProductsLoading>());
  });

  test('load success emits loaded with products', () async {
    repo.productsResults.add(Success([fakeProduct(1), fakeProduct(2)]));
    await vm.load();

    final state = vm.state as ProductsLoaded;
    expect(state.products.map((p) => p.id), [1, 2]);
  });

  test('load failure emits the user-facing message', () async {
    repo.productsResults.add(const Failure(NoInternetException()));
    await vm.load();

    expect(vm.state, isA<ProductsError>());
    expect((vm.state as ProductsError).message, const NoInternetException().userMessage);
  });

  test('retry after an error recovers', () async {
    repo.productsResults
      ..add(const Failure(TimeoutAppException()))
      ..add(Success([fakeProduct(1)]));
    await vm.load();
    await vm.load();

    expect(vm.state, isA<ProductsLoaded>());
  });

  test('a failed refresh keeps the list and returns the error', () async {
    repo.productsResults
      ..add(Success([fakeProduct(1)]))
      ..add(const Failure(NoInternetException()));
    await vm.load();

    final error = await vm.refresh();

    expect(error, isA<NoInternetException>());
    expect((vm.state as ProductsLoaded).products, hasLength(1));
  });

  test('a second load while one is in flight is ignored', () async {
    repo
      ..gate = Completer<void>()
      ..productsResults.add(Success([fakeProduct(1)]));

    final first = vm.load();
    unawaited(vm.load());
    unawaited(vm.refresh());
    repo.gate!.complete();
    await first;

    expect(repo.productsCalls, 1);
  });

  test('disposing mid-request does not throw', () async {
    repo
      ..gate = Completer<void>()
      ..productsResults.add(Success([fakeProduct(1)]));
    final pending = vm.load();
    vm.dispose();
    repo.gate!.complete();

    await expectLater(pending, completes);
    vm = ProductsViewModel(repo); // tearDown disposes this fresh one
  });
}
