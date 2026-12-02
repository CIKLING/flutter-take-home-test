import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:take_home_test_app/features/product/domain/entities/product.dart';
import 'package:take_home_test_app/features/product/presentation/pages/product_form_page.dart';
import 'package:take_home_test_app/features/product/presentation/providers/product_provider.dart';
import 'package:take_home_test_app/features/product/presentation/widgets/confirm_delete_dialog.dart';

/// Product detail styled after the mockup: colored image header, white
/// rounded sheet with category / title / stat cards / description, and a
/// fixed bottom bar with total price, delete and edit actions.
class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key, required this.product});

  final Product product;

  Future<void> _share(BuildContext context) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await Share.share(
        '${product.title} - \$${product.price.toStringAsFixed(2)}\n'
        '${product.description}',
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open the share sheet.')),
      );
    }
  }

  Future<void> _edit(BuildContext context) async {
    final String? message = await Navigator.of(context).push<String?>(
      MaterialPageRoute<String?>(
        builder: (_) => ProductFormPage(product: product),
      ),
    );
    if (message == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _delete(BuildContext context) async {
    final ProductProvider provider = context.read<ProductProvider>();
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool confirmed = await showDeleteConfirmation(context, product);
    if (!confirmed) return;
    final String? error = await provider.deleteProduct(id: product.id);
    if (error != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: colorScheme.error,
        ),
      );
      return;
    }
    navigator.pop('Product deleted');
  }

  String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        // Reflect locally updated data (after edit) in this page.
        final Product current = provider.products.firstWhere(
          (p) => p.id == product.id,
          orElse: () => product,
        );
        final theme = Theme.of(context);
        final ColorScheme colorScheme = theme.colorScheme;
        final double topPadding = MediaQuery.of(context).padding.top;
        return Scaffold(
          body: Column(
            children: [
              // Image header.
              Container(
                width: double.infinity,
                height: 260,
                color: colorScheme.primary,
                child: Stack(
                  children: [
                    Center(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(60, topPadding + 40, 60, 24),
                        child: Image.network(
                          current.thumbnail,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Text(
                            current.title.isNotEmpty
                                ? current.title[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              color: colorScheme.onPrimary,
                              fontSize: 96,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return CircularProgressIndicator(
                              color: colorScheme.onPrimary,
                              strokeWidth: 3,
                            );
                          },
                        ),
                      ),
                    ),
                    Positioned(
                      top: topPadding + 4,
                      left: 4,
                      child: IconButton(
                        tooltip: 'Back',
                        icon: Icon(Icons.arrow_back, color: colorScheme.onPrimary),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                    Positioned(
                      top: topPadding + 4,
                      right: 4,
                      child: IconButton(
                        tooltip: 'Share',
                        icon: Icon(Icons.share, color: colorScheme.onPrimary),
                        onPressed: () => _share(context),
                      ),
                    ),
                  ],
                ),
              ),
              // White rounded sheet.
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Text(
                        _capitalize(current.category),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colorScheme.primary,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        current.title,
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _StatCard(
                            label: 'Rating',
                            value: current.rating.toStringAsFixed(1),
                            icon: Icons.star,
                            iconColor: Colors.amber,
                          ),
                          const SizedBox(width: 10),
                          _StatCard(
                            label: 'Stock',
                            value: '${current.stock} units',
                          ),
                          const SizedBox(width: 10),
                          _StatCard(
                            label: 'Category',
                            value: _capitalize(current.category),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Description',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        current.description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: colorScheme.outlineVariant),
                ),
              ),
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Total price',
                        style: theme.textTheme.labelSmall
                            ?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '\$${current.price.toStringAsFixed(2)}',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    width: 56,
                    height: 48,
                    decoration: BoxDecoration(
                      border: Border.all(color: colorScheme.error, width: 1.5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: IconButton(
                      tooltip: 'Delete',
                      icon: Icon(Icons.delete_outline, color: colorScheme.error),
                      onPressed: () => _delete(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: () => _edit(context),
                      child: const Text('Edit'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    this.icon,
    this.iconColor,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 14, color: iconColor),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
