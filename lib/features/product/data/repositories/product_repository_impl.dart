import 'package:take_home_test_app/features/product/data/datasources/product_remote_datasource.dart';
import 'package:take_home_test_app/features/product/domain/entities/product.dart';
import 'package:take_home_test_app/features/product/domain/entities/product_page.dart';
import 'package:take_home_test_app/features/product/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._remoteDataSource);

  final ProductRemoteDataSource _remoteDataSource;

  @override
  Future<ProductPage> getProducts({required int limit, required int skip}) {
    return _remoteDataSource.getProducts(limit: limit, skip: skip);
  }

  @override
  Future<ProductPage> searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) {
    return _remoteDataSource.searchProducts(
      query: query,
      limit: limit,
      skip: skip,
    );
  }

  @override
  Future<Product> createProduct({
    required String title,
    required String description,
    required String category,
    required double price,
    required String thumbnail,
  }) {
    return _remoteDataSource.createProduct(
      title: title,
      description: description,
      category: category,
      price: price,
      thumbnail: thumbnail,
    );
  }

  @override
  Future<Product> updateProduct({
    required int id,
    required String title,
    required String description,
    required String category,
    required double price,
    required String thumbnail,
  }) {
    return _remoteDataSource.updateProduct(
      id: id,
      title: title,
      description: description,
      category: category,
      price: price,
      thumbnail: thumbnail,
    );
  }

  @override
  Future<void> deleteProduct({required int id}) {
    return _remoteDataSource.deleteProduct(id: id);
  }
}
