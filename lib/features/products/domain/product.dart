import 'package:equatable/equatable.dart';

/// One item from `GET https://dummyjson.com/products`.
///
/// `fromJson` is defensive on purpose: interview APIs often send `null`,
/// ints where you expect doubles, or omit fields. A bad field falls back to
/// a safe default instead of crashing the whole list.
class Product extends Equatable {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    this.brand,
    this.discountPercentage = 0,
    this.rating = 0,
    this.stock = 0,
    this.thumbnail = '',
    this.images = const [],
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];
    return Product(
      // `id` is the only field we refuse to guess: without it we can't
      // navigate to the detail screen. The cast throws a TypeError, which
      // safeCall maps to ParseException.
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? 'Untitled',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      category: json['category'] as String? ?? 'other',
      brand: json['brand'] as String?,
      discountPercentage: (json['discountPercentage'] as num?)?.toDouble() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      thumbnail: json['thumbnail'] as String? ?? '',
      images: rawImages is List<dynamic> ? rawImages.whereType<String>().toList() : const [],
    );
  }

  final int id;
  final String title;
  final String description;
  final double price;
  final String category;
  final String? brand;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String thumbnail;
  final List<String> images;

  bool get inStock => stock > 0;

  /// Price before the discount, for a struck-through "was" price.
  double get originalPrice =>
      discountPercentage <= 0 ? price : price / (1 - discountPercentage / 100);

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    price,
    category,
    brand,
    discountPercentage,
    rating,
    stock,
    thumbnail,
    images,
  ];
}
