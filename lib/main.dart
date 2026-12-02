import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:take_home_test_app/features/product/data/datasources/product_remote_datasource.dart';
import 'package:take_home_test_app/features/product/data/repositories/product_repository_impl.dart';
import 'package:take_home_test_app/features/product/domain/repositories/product_repository.dart';
import 'package:take_home_test_app/features/product/domain/usecases/create_product.dart';
import 'package:take_home_test_app/features/product/domain/usecases/delete_product.dart';
import 'package:take_home_test_app/features/product/domain/usecases/get_products.dart';
import 'package:take_home_test_app/features/product/domain/usecases/search_products.dart';
import 'package:take_home_test_app/features/product/domain/usecases/update_product.dart';
import 'package:take_home_test_app/features/product/presentation/pages/product_list_page.dart';
import 'package:take_home_test_app/features/product/presentation/providers/product_provider.dart';

void main() {
  // Dependency wiring: http.Client -> datasource -> repository -> usecases
  // -> ChangeNotifierProvider.
  final http.Client client = http.Client();
  final ProductRemoteDataSource datasource = ProductRemoteDataSourceImpl(client);
  final ProductRepository repository = ProductRepositoryImpl(datasource);

  runApp(
    TakeHomeTestApp(
      productProvider: ProductProvider(
        getProductsUseCase: GetProducts(repository),
        searchProductsUseCase: SearchProducts(repository),
        createProductUseCase: CreateProduct(repository),
        updateProductUseCase: UpdateProduct(repository),
        deleteProductUseCase: DeleteProduct(repository),
      ),
    ),
  );
}

class TakeHomeTestApp extends StatelessWidget {
  const TakeHomeTestApp({super.key, required this.productProvider});

  final ProductProvider productProvider;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ProductProvider>.value(
      value: productProvider,
      child: MaterialApp(
        title: 'Product Catalog',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(centerTitle: false),
        ),
        home: const ProductListPage(),
      ),
    );
  }
}
