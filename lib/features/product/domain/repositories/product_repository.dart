import 'package:take_home_test_app/features/product/domain/entities/product.dart';
import 'package:take_home_test_app/features/product/domain/entities/product_page.dart';

abstract class ProductRepository {
  Future<ProductPage> getProducts({required int limit, required int skip});

  Future<ProductPage> searchProducts({
    required String query,
    required int limit,
    required int skip,
  });

  Future<Product> createProduct({
    required String title,
    required String description,
    required String category,
    required double price,
    required String thumbnail,
  });

  Future<Product> updateProduct({
    required int id,
    required String title,
    required String description,
    required String category,
    required double price,
    required String thumbnail,
  });

  Future<void> deleteProduct({required int id});
}
