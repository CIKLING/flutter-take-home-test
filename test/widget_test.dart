import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:take_home_test_app/features/product/domain/entities/product.dart';
import 'package:take_home_test_app/features/product/domain/entities/product_page.dart';
import 'package:take_home_test_app/features/product/domain/repositories/product_repository.dart';
import 'package:take_home_test_app/features/product/domain/usecases/create_product.dart';
import 'package:take_home_test_app/features/product/domain/usecases/delete_product.dart';
import 'package:take_home_test_app/features/product/domain/usecases/get_products.dart';
import 'package:take_home_test_app/features/product/domain/usecases/search_products.dart';
import 'package:take_home_test_app/features/product/domain/usecases/update_product.dart';
import 'package:take_home_test_app/features/product/presentation/pages/product_form_page.dart';
import 'package:take_home_test_app/features/product/presentation/providers/product_provider.dart';
import 'package:take_home_test_app/features/product/presentation/widgets/list_state_views.dart';

/// Minimal fake repository that returns constant data, avoiding real network.
class _FakeRepository implements ProductRepository {
  const _FakeRepository();

  @override
  Future<ProductPage> getProducts({required int limit, required int skip}) async {
    return const ProductPage(
      products: [],
      total: 0,
      skip: 0,
      limit: 20,
    );
  }

  @override
  Future<ProductPage> searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) async {
    return const ProductPage(
      products: [],
      total: 0,
      skip: 0,
      limit: 20,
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
      id: 0,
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

void main() {
  group('ProductFormPage', () {
    testWidgets('renders the create form', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (context) => ProductProvider(
            getProductsUseCase: const GetProducts(_FakeRepository()),
            searchProductsUseCase: const SearchProducts(_FakeRepository()),
            createProductUseCase: const CreateProduct(_FakeRepository()),
            updateProductUseCase: const UpdateProduct(_FakeRepository()),
            deleteProductUseCase: const DeleteProduct(_FakeRepository()),
          ),
          child: const MaterialApp(home: ProductFormPage()),
        ),
      );
      expect(find.text('Title'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -1200));
      await tester.pumpAndSettle();
      expect(find.byType(FilledButton), findsOneWidget);
    });
  });

  testWidgets('EmptyView shows its message', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: EmptyView(message: 'No products available')),
      ),
    );
    expect(find.text('No products available'), findsOneWidget);
  });

  testWidgets('ErrorView retry callback fires', (WidgetTester tester) async {
    final Completer<void> retryCalled = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorView(
            message: 'Something went wrong',
            onRetry: () => retryCalled.complete(),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(retryCalled.isCompleted, isTrue);
  });
}
