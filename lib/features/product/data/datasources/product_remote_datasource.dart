import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:take_home_test_app/core/error/exceptions.dart';
import 'package:take_home_test_app/features/product/data/models/product_model.dart';
import 'package:take_home_test_app/features/product/domain/entities/product.dart';
import 'package:take_home_test_app/features/product/domain/entities/product_page.dart';

abstract class ProductRemoteDataSource {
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

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  ProductRemoteDataSourceImpl(this._client);

  final http.Client _client;

  static const String _baseUrl = 'https://dummyjson.com';
  static const Duration _timeout = Duration(seconds: 15);

  static const Map<String, String> _headers = <String, String>{
    'Content-Type': 'application/json',
  };

  @override
  Future<ProductPage> getProducts({required int limit, required int skip}) async {
    final uri = Uri.parse(
      '$_baseUrl/products?limit=$limit&skip=$skip',
    );
    final json = await _send('GET', uri);
    return _toProductPage(json);
  }

  @override
  Future<ProductPage> searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/products/search?q=${Uri.encodeComponent(query)}&limit=$limit&skip=$skip',
    );
    final json = await _send('GET', uri);
    return _toProductPage(json);
  }

  @override
  Future<Product> createProduct({
    required String title,
    required String description,
    required String category,
    required double price,
    required String thumbnail,
  }) async {
    final uri = Uri.parse('$_baseUrl/products/add');
    final body = <String, dynamic>{
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'thumbnail': thumbnail,
    };
    final json = await _send('POST', uri, body: body);
    return ProductModel.fromJson(json);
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
    final uri = Uri.parse('$_baseUrl/products/$id');
    final body = <String, dynamic>{
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'thumbnail': thumbnail,
    };
    final json = await _send('PUT', uri, body: body);
    return ProductModel.fromJson(json);
  }

  @override
  Future<void> deleteProduct({required int id}) async {
    final uri = Uri.parse('$_baseUrl/products/$id');
    await _send('DELETE', uri);
  }

  /// Sends an HTTP request and decodes a JSON object response,
  /// converting every low level failure into an [AppException].
  Future<Map<String, dynamic>> _send(
    String method,
    Uri uri, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final http.Response response;
      switch (method) {
        case 'POST':
          response = await _client
              .post(
                uri,
                headers: _headers,
                body: jsonEncode(body),
              )
              .timeout(_timeout);
        case 'PUT':
          response = await _client
              .put(
                uri,
                headers: _headers,
                body: jsonEncode(body),
              )
              .timeout(_timeout);
        case 'DELETE':
          response = await _client.delete(uri).timeout(_timeout);
        default:
          response = await _client.get(uri).timeout(_timeout);
      }
      return _decodeObjectResponse(response);
    } on SocketException {
      throw const AppException(
        'No internet connection. Please check your network and try again.',
      );
    } on TimeoutException {
      throw const AppException(
        'The request took too long. Please try again.',
      );
    } on http.ClientException {
      throw const AppException(
        'Could not reach the server. Please check your connection and try again.',
      );
    } on FormatException {
      throw const AppException(
        'The server sent data in an unexpected format. Please try again later.',
      );
    }
  }

  Map<String, dynamic> _decodeObjectResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AppException(_serverMessage(response));
    }
    if (response.body.isEmpty) return <String, dynamic>{};
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const AppException(
        'The server sent data in an unexpected format. Please try again later.',
      );
    }
    return decoded;
  }

  /// Extracts a friendly error message from an error response body,
  /// falling back to a generic message.
  String _serverMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message'];
        if (message is String && message.isNotEmpty) return message;
      }
    } on FormatException {
      // Ignore — fall through to the generic message.
    }
    return 'Request failed (${response.statusCode}). Please try again.';
  }

  ProductPage _toProductPage(Map<String, dynamic> json) {
    final rawProducts = json['products'];
    final products = <Product>[];
    if (rawProducts is List) {
      for (final item in rawProducts) {
        if (item is Map<String, dynamic>) {
          products.add(ProductModel.fromJson(item));
        }
      }
    }
    return ProductPage(
      products: products,
      total: (json['total'] as num?)?.toInt() ?? products.length,
      skip: (json['skip'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? products.length,
    );
  }
}
