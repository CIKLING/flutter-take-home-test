import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:take_home_test_app/features/product/domain/entities/product.dart';
import 'package:take_home_test_app/features/product/presentation/pages/product_detail_page.dart';
import 'package:take_home_test_app/features/product/presentation/pages/product_form_page.dart';
import 'package:take_home_test_app/features/product/presentation/providers/product_provider.dart';
import 'package:take_home_test_app/features/product/presentation/widgets/confirm_delete_dialog.dart';
import 'package:take_home_test_app/features/product/presentation/widgets/list_state_views.dart';
import 'package:take_home_test_app/features/product/presentation/widgets/product_tile.dart';
import 'package:take_home_test_app/features/product/presentation/widgets/skeleton_product_list.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  static const double _loadMoreThreshold = 200;
  static const Duration _searchDebounce = Duration(milliseconds: 500);

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ProductProvider provider = context.read<ProductProvider>();
      if (provider.status == ProductListStatus.initial) {
        provider.loadInitial();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final ScrollPosition position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _loadMoreThreshold) {
      context.read<ProductProvider>().loadMore();
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(_searchDebounce, () {
      if (!mounted) return;
      context.read<ProductProvider>().search(value);
    });
  }

  Future<void> _openForm({Product? product}) async {
    final String? message = await Navigator.of(context).push<String?>(
      MaterialPageRoute<String?>(
        builder: (_) => ProductFormPage(product: product),
      ),
    );
    if (message == null || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openDetail(Product product) async {
    final String? message = await Navigator.of(context).push<String?>(
      MaterialPageRoute<String?>(
        builder: (_) => ProductDetailPage(product: product),
      ),
    );
    if (message == null || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _deleteProduct(Product product) async {
    final BuildContext pageContext = context;
    final ProductProvider provider = pageContext.read<ProductProvider>();
    final ScaffoldMessengerState messenger =
        ScaffoldMessenger.of(pageContext);
    final ColorScheme colorScheme = Theme.of(pageContext).colorScheme;
    final bool confirmed = await showDeleteConfirmation(pageContext, product);
    if (!confirmed) return;
    final String? error = await provider.deleteProduct(id: product.id);
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(error ?? 'Product deleted'),
        backgroundColor: error == null ? null : colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Material(
              color: Theme.of(context).colorScheme.primary,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _openForm(),
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(Icons.add,
                      color: Theme.of(context).colorScheme.onPrimary),
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(68),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              onSubmitted: (value) {
                _debounce?.cancel();
                if (!mounted) return;
                context.read<ProductProvider>().search(value);
              },
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchController,
                  builder: (context, value, _) {
                    if (value.text.isEmpty) return const SizedBox.shrink();
                    return IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged('');
                      },
                    );
                  },
                ),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Consumer<ProductProvider>(
        builder: (context, provider, _) {
          switch (provider.status) {
            case ProductListStatus.initial:
            case ProductListStatus.loading:
              if (provider.products.isEmpty) {
                return const SkeletonProductList();
              }
              // Keep the current results visible while a new query loads.
              return Column(
                children: [
                  const LinearProgressIndicator(minHeight: 3),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: provider.refresh,
                      child: _ProductListView(
                        provider: provider,
                        scrollController: _scrollController,
                        onOpenDetail: _openDetail,
                        onEdit: _openForm,
                        onDelete: _deleteProduct,
                      ),
                    ),
                  ),
                ],
              );
            case ProductListStatus.error:
              return ErrorView(
                message: provider.errorMessage,
                onRetry: provider.retry,
              );
            case ProductListStatus.success:
              if (provider.products.isEmpty) {
                return RefreshIndicator(
                  onRefresh: provider.refresh,
                  child: EmptyView(
                    message: provider.isSearching
                        ? 'No products found for "${provider.query}".'
                        : 'No products available yet.',
                    icon: provider.isSearching
                        ? Icons.search_off
                        : Icons.inventory_2_outlined,
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: provider.refresh,
                child: _ProductListView(
                  provider: provider,
                  scrollController: _scrollController,
                  onOpenDetail: _openDetail,
                  onEdit: _openForm,
                  onDelete: _deleteProduct,
                ),
              );
          }
        },
      ),
    );
  }
}

class _ProductListView extends StatelessWidget {
  const _ProductListView({
    required this.provider,
    required this.scrollController,
    required this.onOpenDetail,
    required this.onEdit,
    required this.onDelete,
  });

  final ProductProvider provider;
  final ScrollController scrollController;
  final ValueChanged<Product> onOpenDetail;
  final Future<void> Function({Product? product}) onEdit;
  final Future<void> Function(Product product) onDelete;

  @override
  Widget build(BuildContext context) {
    final List<Product> products = provider.products;
    final bool showFooter = provider.hasMore || provider.isLoadingMore;
    return ListView.builder(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: products.length + (showFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= products.length) {
          if (!provider.isLoadingMore) return const SizedBox(height: 8);
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          );
        }
        final Product product = products[index];
        return ProductTile(
          product: product,
          onTap: () => onOpenDetail(product),
          onEdit: () => onEdit(product: product),
          onDelete: () => onDelete(product),
        );
      },
    );
  }
}
