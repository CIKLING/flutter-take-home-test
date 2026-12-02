import 'package:take_home_test_app/features/product/domain/entities/product_page.dart';
import 'package:take_home_test_app/features/product/domain/repositories/product_repository.dart';

class SearchProducts {
  const SearchProducts(this.repository);

  final ProductRepository repository;

  Future<ProductPage> call({
    required String query,
    required int limit,
    required int skip,
  }) {
    return repository.searchProducts(query: query, limit: limit, skip: skip);
  }
}
