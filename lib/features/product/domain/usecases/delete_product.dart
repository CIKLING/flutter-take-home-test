import 'package:take_home_test_app/features/product/domain/repositories/product_repository.dart';

class DeleteProduct {
  const DeleteProduct(this.repository);

  final ProductRepository repository;

  Future<void> call({required int id}) {
    return repository.deleteProduct(id: id);
  }
}
