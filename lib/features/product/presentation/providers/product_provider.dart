import 'package:flutter/foundation.dart';
import 'package:take_home_test_app/core/error/exceptions.dart';
import 'package:take_home_test_app/features/product/domain/entities/product.dart';
import 'package:take_home_test_app/features/product/domain/entities/product_page.dart';
import 'package:take_home_test_app/features/product/domain/usecases/create_product.dart';
import 'package:take_home_test_app/features/product/domain/usecases/delete_product.dart';
import 'package:take_home_test_app/features/product/domain/usecases/get_products.dart';
import 'package:take_home_test_app/features/product/domain/usecases/search_products.dart';
import 'package:take_home_test_app/features/product/domain/usecases/update_product.dart';

enum ProductListStatus { initial, loading, success, error }

/// State container for the product list, search and CRUD operations.
///
/// All business logic lives here (never inside widgets). DummyJSON only
/// simulates CRUD, so after a successful create/update/delete the local
/// [products] list is updated manually to refresh the UI.
class ProductProvider extends ChangeNotifier {
  ProductProvider({
    required this.getProductsUseCase,
    required this.searchProductsUseCase,
    required this.createProductUseCase,
    required this.updateProductUseCase,
    required this.deleteProductUseCase,
  });

  static const int pageSize = 20;

  final GetProducts getProductsUseCase;
  final SearchProducts searchProductsUseCase;
  final CreateProduct createProductUseCase;
  final UpdateProduct updateProductUseCase;
  final DeleteProduct deleteProductUseCase;

  List<Product> _products = const <Product>[];
  ProductListStatus _status = ProductListStatus.initial;
  String _errorMessage = '';
  String _query = '';
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _serverFetched = 0;
  int _total = 0;
  int _requestId = 0;
  bool _isSaving = false;
  bool _isDeleting = false;

  // Local CRUD overlay — DummyJSON does not persist changes, so created,
  // updated and deleted products are remembered here and re-applied after
  // every server fetch (pull to refresh, new search, load more).
  final List<Product> _createdLocally = <Product>[];
  final Map<int, Product> _updatedLocally = <int, Product>{};
  final Set<int> _deletedLocally = <int>{};

  List<Product> get products => _products;
  ProductListStatus get status => _status;
  String get errorMessage => _errorMessage;
  String get query => _query;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  bool get isSaving => _isSaving;
  bool get isDeleting => _isDeleting;
  bool get isSearching => _query.isNotEmpty;

  /// Initial load / retry: shows the full screen loading state.
  Future<void> loadInitial() => _loadFirstPage(showLoading: true);

  /// Same as [loadInitial], exposed for the error view's Retry button.
  Future<void> retry() => _loadFirstPage(showLoading: true);

  /// Pull to refresh: keeps the current list visible while reloading,
  /// resets pagination back to skip = 0.
  Future<void> refresh() {
    return _loadFirstPage(showLoading: _status != ProductListStatus.success);
  }

  /// Starts a new search (pagination is reset for every query).
  /// The widget layer debounces keystrokes before calling this.
  Future<void> search(String query) async {
    _query = query.trim();
    await _loadFirstPage(showLoading: true);
  }

  /// Loads the next page. Guarded against double fetches.
  Future<void> loadMore() async {
    if (_isLoadingMore || _status != ProductListStatus.success || !_hasMore) {
      return;
    }
    _isLoadingMore = true;
    final requestId = ++_requestId;
    notifyListeners();
    try {
      final ProductPage page = await _fetchPage(skip: _serverFetched);
      if (requestId != _requestId) return; // stale response, ignore
      _serverFetched += page.products.length;
      _total = page.total;
      _products = <Product>[..._products, ..._mergeServerPage(page.products)];
      _hasMore = page.products.isNotEmpty && _serverFetched < _total;
      _isLoadingMore = false;
      notifyListeners();
    } on AppException catch (e) {
      if (requestId != _requestId) return;
      _isLoadingMore = false;
      _status = ProductListStatus.error;
      _errorMessage = e.message;
      notifyListeners();
    } catch (_) {
      if (requestId != _requestId) return;
      _isLoadingMore = false;
      _status = ProductListStatus.error;
      _errorMessage = 'Something went wrong. Please try again.';
      notifyListeners();
    }
  }

  /// Creates a product. Returns `null` on success or a friendly error
  /// message on failure (for the caller to show in a snackbar).
  Future<String?> createProduct({
    required String title,
    required String description,
    required String category,
    required double price,
    required String thumbnail,
  }) async {
    _isSaving = true;
    notifyListeners();
    try {
      final Product product = await createProductUseCase(
        title: title,
        description: description,
        category: category,
        price: price,
        thumbnail: thumbnail,
      );
      _isSaving = false;
      _products = <Product>[product, ..._products];
      _createdLocally.add(product);
      notifyListeners();
      return null;
    } on AppException catch (e) {
      _isSaving = false;
      notifyListeners();
      return e.message;
    } catch (_) {
      _isSaving = false;
      notifyListeners();
      return 'Something went wrong. Please try again.';
    }
  }

  /// Updates a product locally after a successful API call.
  Future<String?> updateProduct({
    required int id,
    required String title,
    required String description,
    required String category,
    required double price,
    required String thumbnail,
  }) async {
    _isSaving = true;
    notifyListeners();
    try {
      final Product updated = await updateProductUseCase(
        id: id,
        title: title,
        description: description,
        category: category,
        price: price,
        thumbnail: thumbnail,
      );
      _isSaving = false;
      _products = _products
          .map((p) => p.id == updated.id ? updated : p)
          .toList(growable: false);
      _updatedLocally[updated.id] = updated;
      notifyListeners();
      return null;
    } on AppException catch (e) {
      _isSaving = false;
      notifyListeners();
      return e.message;
    } catch (_) {
      _isSaving = false;
      notifyListeners();
      return 'Something went wrong. Please try again.';
    }
  }

  /// Deletes a product locally after a successful API call.
  Future<String?> deleteProduct({required int id}) async {
    _isDeleting = true;
    notifyListeners();
    try {
      await deleteProductUseCase(id: id);
      _isDeleting = false;
      _products = _products.where((p) => p.id != id).toList(growable: false);
      _deletedLocally.add(id);
      notifyListeners();
      return null;
    } on AppException catch (e) {
      _isDeleting = false;
      notifyListeners();
      return e.message;
    } catch (_) {
      _isDeleting = false;
      notifyListeners();
      return 'Something went wrong. Please try again.';
    }
  }

  Future<void> _loadFirstPage({required bool showLoading}) async {
    final requestId = ++_requestId;
    if (showLoading) {
      _status = ProductListStatus.loading;
      _errorMessage = '';
      notifyListeners();
    }
    try {
      final ProductPage page = await _fetchPage(skip: 0);
      if (requestId != _requestId) return; // stale response, ignore
      _products = _mergeServerPage(page.products, isFirstPage: true);
      _total = page.total;
      _serverFetched = page.products.length;
      _hasMore = page.products.isNotEmpty && _serverFetched < _total;
      _isLoadingMore = false;
      _status = ProductListStatus.success;
      _errorMessage = '';
      notifyListeners();
    } on AppException catch (e) {
      if (requestId != _requestId) return;
      _isLoadingMore = false;
      _status = ProductListStatus.error;
      _errorMessage = e.message;
      notifyListeners();
    } catch (_) {
      if (requestId != _requestId) return;
      _isLoadingMore = false;
      _status = ProductListStatus.error;
      _errorMessage = 'Something went wrong. Please try again.';
      notifyListeners();
    }
  }

  Future<ProductPage> _fetchPage({required int skip}) {
    final String currentQuery = _query;
    if (currentQuery.isEmpty) {
      return getProductsUseCase(limit: pageSize, skip: skip);
    }
    return searchProductsUseCase(
      query: currentQuery,
      limit: pageSize,
      skip: skip,
    );
  }

  /// Applies the local CRUD overlay and the search rule (product title must
  /// contain the query, case-insensitive) on top of a server page.
  List<Product> _mergeServerPage(
    List<Product> serverProducts, {
    bool isFirstPage = false,
  }) {
    Iterable<Product> merged = serverProducts
        .where((p) => !_deletedLocally.contains(p.id))
        .map((p) => _updatedLocally[p.id] ?? p);
    if (isFirstPage) {
      merged = <Product>[
        ..._createdLocally.reversed.where((p) => !_deletedLocally.contains(p.id)),
        ...merged,
      ];
    }
    final String query = _query.trim().toLowerCase();
    if (query.isNotEmpty) {
      merged = merged.where((p) => p.title.toLowerCase().contains(query));
    }
    return merged.toList(growable: false);
  }
}
