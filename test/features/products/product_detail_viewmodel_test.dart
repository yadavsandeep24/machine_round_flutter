import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/core/error/app_exception.dart';
import 'package:machine_round/core/result/result.dart';
import 'package:machine_round/features/products/presentation/detail/product_detail_viewmodel.dart';

import 'fake_product_repository.dart';

void main() {
  late FakeProductRepository repo;

  setUp(() => repo = FakeProductRepository());

  test('with an initial product it shows it and skips the network', () async {
    final vm = ProductDetailViewModel(repo, id: 3, initial: fakeProduct(3));
    await vm.init();

    expect((vm.state as ProductDetailLoaded).product.id, 3);
    expect(repo.productCalls, 0);
    vm.dispose();
  });

  test('a deep link (no initial) fetches by id', () async {
    repo.productResult = Success(fakeProduct(7));
    final vm = ProductDetailViewModel(repo, id: 7);
    expect(vm.state, isA<ProductDetailLoading>());

    await vm.init();

    expect((vm.state as ProductDetailLoaded).product.id, 7);
    expect(repo.productCalls, 1);
    vm.dispose();
  });

  test('a failed fetch shows the error, retry recovers', () async {
    repo.productResult = const Failure(NotFoundException());
    final vm = ProductDetailViewModel(repo, id: 9);
    await vm.init();
    expect(vm.state, isA<ProductDetailError>());

    repo.productResult = Success(fakeProduct(9));
    await vm.load();
    expect(vm.state, isA<ProductDetailLoaded>());
    vm.dispose();
  });
}
