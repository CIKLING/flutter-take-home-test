import 'package:take_home_test_app/features/product/domain/entities/product.dart';

/// One page of products plus pagination metadata.
class ProductPage {
  const ProductPage({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<Product> products;

  /// Total number of products available on the server.
  final int total;
  final int skip;
  final int limit;
}
