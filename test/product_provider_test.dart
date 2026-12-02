// Regression test for search title-only filter and CRUD overlay persistence.
import 'package:flutter_test/flutter_test.dart';
import 'package:take_home_test_app/features/product/domain/entities/product.dart';
import 'package:take_home_test_app/features/product/domain/entities/product_page.dart';
import 'package:take_home_test_app/features/product/domain/repositories/product_repository.dart';
import 'package:take_home_test_app/features/product/domain/usecases/create_product.dart';
import 'package:take_home_test_app/features/product/domain/usecases/delete_product.dart';
import 'package:take_home_test_app/features/product/domain/usecases/get_products.dart';
import 'package:take_home_test_app/features/product/domain/usecases/search_products.dart';
import 'package:take_home_test_app/features/product/domain/usecases/update_product.dart';
import 'package:take_home_test_app/features/product/presentation/providers/product_provider.dart';

/// Fake repository returning configured products, avoiding real network.
class _FakeRepo implements ProductRepository {
  _FakeRepo({this.all = const <Product>[], this.searchResults = const <Product>[]});

  /// Products returned by [getProducts] (pull-to-refresh / initial load).
  final List<Product> all;

  /// Products returned by [searchProducts] (server search results).
  final List<Product> searchResults;

  @override
  Future<ProductPage> getProducts({required int limit, required int skip}) async {
    return ProductPage(products: all, total: all.length, skip: 0, limit: limit);
  }

  @override
  Future<ProductPage> searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) async {
    return ProductPage(
      products: searchResults,
      total: searchResults.length,
      skip: 0,
      limit: limit,
    );
  }

  @override
  Future<Product> createProduct({
    required String title,
    required String description,
    required String category,
    required double price,
    required String thumbnail,
  }) async {
    return Product(
      id: 999,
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
  }) async {
    return Product(
      id: id,
      title: title,
      description: description,
      category: category,
      price: price,
      thumbnail: thumbnail,
    );
  }

  @override
  Future<void> deleteProduct({required int id}) async {}
}

ProductProvider _buildProvider(ProductRepository repo) {
  return ProductProvider(
    getProductsUseCase: GetProducts(repo),
    searchProductsUseCase: SearchProducts(repo),
    createProductUseCase: CreateProduct(repo),
    updateProductUseCase: UpdateProduct(repo),
    deleteProductUseCase: DeleteProduct(repo),
  );
}

void main() {
  const Product redLipstick = Product(
    id: 1,
    title: 'Red Lipstick',
    description: 'A red lipstick',
    category: 'beauty',
    price: 12.99,
    thumbnail: 'https://example.com/red-lipstick.jpg',
  );
  const Product beefSteak = Product(
    id: 2,
    title: 'Beef Steak',
    description: 'Red meat, delicious',
    category: 'food',
    price: 19.99,
    thumbnail: 'https://example.com/beef.jpg',
  );
  const Product redOnions = Product(
    id: 3,
    title: 'Red Onions',
    description: 'Fresh red onions',
    category: 'vegetables',
    price: 3.50,
    thumbnail: 'https://example.com/red-onions.jpg',
  );

  group('Search title-only filter', () {
    test('search "red" shows only products whose title contains "red"', () async {
      // Server returns 3 items (id 2 matches only by description, like DummyJSON).
      final provider = _buildProvider(
        _FakeRepo(
          all: const [redLipstick, beefSteak, redOnions],
          searchResults: const [redLipstick, beefSteak, redOnions],
        ),
      );

      await provider.loadInitial(); // no query: everything visible
      expect(provider.products.length, 3);

      await provider.search('red');
      expect(provider.products.length, 2);
      expect(provider.products.any((p) => p.id == 1), isTrue);
      expect(provider.products.any((p) => p.id == 3), isTrue);
      expect(provider.products.any((p) => p.id == 2), isFalse);
    });

    test('search "beef" shows only Beef Steak', () async {
      final provider = _buildProvider(
        _FakeRepo(
          all: const [redLipstick, beefSteak, redOnions],
          searchResults: const [redLipstick, beefSteak, redOnions],
        ),
      );

      await provider.search('beef');
      expect(provider.products.length, 1);
      expect(provider.products.single.id, 2);
    });
  });

  group('CRUD overlay persistence', () {
    test('created product survives pull-to-refresh', () async {
      final provider = _buildProvider(_FakeRepo());

      await provider.createProduct(
        title: 'New Product',
        description: 'desc',
        category: 'cat',
        price: 1.0,
        thumbnail: 'https://example.com/new.jpg',
      );
      expect(provider.products.length, 1);

      // Server still has nothing (DummyJSON does not persist) — overlay keeps it.
      await provider.refresh();
      expect(provider.products.length, 1);
      expect(provider.products.first.title, 'New Product');
    });

    test('deleted product stays deleted after refresh', () async {
      final provider = _buildProvider(_FakeRepo(all: const [beefSteak]));

      await provider.loadInitial();
      expect(provider.products.length, 1);

      await provider.deleteProduct(id: 2);
      expect(provider.products.length, 0);

      // Refresh re-fetches from server; overlay excludes id 2 again.
      await provider.refresh();
      expect(provider.products.length, 0);
    });

    test('updated product keeps local change after refresh', () async {
      final provider = _buildProvider(_FakeRepo(all: const [beefSteak]));

      await provider.loadInitial();
      await provider.updateProduct(
        id: 2,
        title: 'Beef Steak Deluxe',
        description: 'updated',
        category: 'food',
        price: 25.0,
        thumbnail: 'https://example.com/beef.jpg',
      );
      expect(provider.products.single.title, 'Beef Steak Deluxe');

      // Server returns the old title again — overlay re-applies the update.
      await provider.refresh();
      expect(provider.products.single.title, 'Beef Steak Deluxe');
    });
  });
}
