import 'package:take_home_test_app/features/product/domain/entities/product.dart';
import 'package:take_home_test_app/features/product/domain/repositories/product_repository.dart';

class UpdateProduct {
  const UpdateProduct(this.repository);

  final ProductRepository repository;

  Future<Product> call({
    required int id,
    required String title,
    required String description,
    required String category,
    required double price,
    required String thumbnail,
  }) {
    return repository.updateProduct(
      id: id,
      title: title,
      description: description,
      category: category,
      price: price,
      thumbnail: thumbnail,
    );
  }
}
