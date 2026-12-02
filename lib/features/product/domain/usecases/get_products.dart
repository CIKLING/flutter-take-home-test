import 'package:take_home_test_app/features/product/domain/entities/product_page.dart';
import 'package:take_home_test_app/features/product/domain/repositories/product_repository.dart';

class GetProducts {
  const GetProducts(this.repository);

  final ProductRepository repository;

  Future<ProductPage> call({required int limit, required int skip}) {
    return repository.getProducts(limit: limit, skip: skip);
  }
}
