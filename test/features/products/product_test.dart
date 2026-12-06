import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/features/products/domain/product.dart';

void main() {
  test('parses a full dummyjson product, converting ints to doubles', () {
    final product = Product.fromJson({
      'id': 1,
      'title': 'Mascara',
      'description': 'Nice',
      'price': 10, // int on the wire
      'category': 'beauty',
      'brand': 'Essence',
      'discountPercentage': 20,
      'rating': 4,
      'stock': 5,
      'thumbnail': 'https://x/t.png',
      'images': ['https://x/1.png', 42, null],
    });

    expect(product.price, 10.0);
    expect(product.rating, 4.0);
    expect(product.images, ['https://x/1.png']); // non-strings dropped
    expect(product.originalPrice, closeTo(12.5, 0.001));
    expect(product.inStock, isTrue);
  });

  test('missing and null fields fall back to safe defaults', () {
    final product = Product.fromJson({'id': 2, 'title': null, 'price': null});

    expect(product.title, 'Untitled');
    expect(product.price, 0);
    expect(product.brand, isNull);
    expect(product.images, isEmpty);
    expect(product.inStock, isFalse);
  });

  test('a missing id throws so safeCall reports a ParseException', () {
    expect(() => Product.fromJson({'title': 'No id'}), throwsA(isA<TypeError>()));
  });
}
