import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:take_home_test_app/features/product/domain/entities/product.dart';
import 'package:take_home_test_app/features/product/presentation/providers/product_provider.dart';

/// Single page used for both create (product == null) and edit.
class ProductFormPage extends StatefulWidget {
  const ProductFormPage({super.key, this.product});

  /// When provided the page edits this product, otherwise it creates one.
  final Product? product;

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _categoryController;
  late final TextEditingController _priceController;
  late final TextEditingController _thumbnailController;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final Product? product = widget.product;
    _titleController = TextEditingController(text: product?.title ?? '');
    _descriptionController =
        TextEditingController(text: product?.description ?? '');
    _categoryController = TextEditingController(text: product?.category ?? '');
    _priceController = TextEditingController(
      text: product == null ? '' : product.price.toString(),
    );
    _thumbnailController =
        TextEditingController(text: product?.thumbnail ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _priceController.dispose();
    _thumbnailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final ProductProvider provider = context.read<ProductProvider>();
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    final String title = _titleController.text.trim();
    final String description = _descriptionController.text.trim();
    final String category = _categoryController.text.trim();
    final double price =
        double.tryParse(_priceController.text.trim()) ?? 0;
    final String thumbnail = _thumbnailController.text.trim();

    final String? error;
    if (_isEdit) {
      error = await provider.updateProduct(
        id: widget.product!.id,
        title: title,
        description: description,
        category: category,
        price: price,
        thumbnail: thumbnail,
      );
    } else {
      error = await provider.createProduct(
        title: title,
        description: description,
        category: category,
        price: price,
        thumbnail: thumbnail,
      );
    }

    if (error != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: colorScheme.error,
        ),
      );
      return;
    }
    navigator.pop(_isEdit ? 'Product updated' : 'Product created');
  }

  String? _validateTitle(String? value) {
    final String v = value?.trim() ?? '';
    if (v.isEmpty) return 'Title is required';
    if (v.length < 3) return 'Title must be at least 3 characters';
    return null;
  }

  String? _validateDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Description is required';
    }
    return null;
  }

  String? _validateCategory(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Category is required';
    }
    return null;
  }

  String? _validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) return 'Price is required';
    final double? price = double.tryParse(value.trim());
    if (price == null) return 'Price must be a valid number';
    if (price <= 0) return 'Price must be greater than 0';
    return null;
  }

  String? _validateThumbnail(String? value) {
    final String v = value?.trim() ?? '';
    if (v.isEmpty) return 'Thumbnail URL is required';
    final Uri? uri = Uri.tryParse(v);
    if (uri == null ||
        !(uri.isScheme('http') || uri.isScheme('https')) ||
        uri.host.isEmpty) {
      return 'Enter a valid URL (http:// or https://)';
    }
    return null;
  }

  Widget _buildFieldLabel(BuildContext context, String label) {
    final theme = Theme.of(context);
    return Text(
      label,
      style: theme.textTheme.titleSmall
          ?.copyWith(fontWeight: FontWeight.w600),
    );
  }

  Widget _buildThumbnailPreview(BuildContext context) {
    final String url = _thumbnailController.text.trim();
    final Uri? uri = Uri.tryParse(url);
    final bool isValidUrl = uri != null &&
        (uri.isScheme('http') || uri.isScheme('https')) &&
        uri.host.isNotEmpty;
    return SizedBox.square(
      dimension: 40,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: isValidUrl
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _thumbnailPlaceholder(context),
              )
            : _thumbnailPlaceholder(context),
      ),
    );
  }

  Widget _thumbnailPlaceholder(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.primaryContainer,
      child: Center(
        child: Text(
          widget.product != null && widget.product!.title.isNotEmpty
              ? widget.product!.title[0].toUpperCase()
              : '?',
          style: TextStyle(
            color: theme.colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isSaving =
        context.select<ProductProvider, bool>((p) => p.isSaving);
    final OutlineInputBorder fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Product' : 'Create Product'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildFieldLabel(context, 'Title'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: 'Red Lipstick',
                  filled: true,
                  fillColor:
                      Theme.of(context).colorScheme.surfaceContainerHighest,
                  border: fieldBorder,
                  enabledBorder: fieldBorder,
                  focusedBorder: fieldBorder.copyWith(
                    borderSide:
                        BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                  ),
                ),
                validator: _validateTitle,
              ),
              const SizedBox(height: 20),
              _buildFieldLabel(context, 'Description'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: 'Matte finish, long lasting',
                  filled: true,
                  fillColor:
                      Theme.of(context).colorScheme.surfaceContainerHighest,
                  border: fieldBorder,
                  enabledBorder: fieldBorder,
                  focusedBorder: fieldBorder.copyWith(
                    borderSide:
                        BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                  ),
                ),
                validator: _validateDescription,
              ),
              const SizedBox(height: 20),
              _buildFieldLabel(context, 'Category'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _categoryController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: 'beauty',
                  filled: true,
                  fillColor:
                      Theme.of(context).colorScheme.surfaceContainerHighest,
                  border: fieldBorder,
                  enabledBorder: fieldBorder,
                  focusedBorder: fieldBorder.copyWith(
                    borderSide:
                        BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                  ),
                ),
                validator: _validateCategory,
              ),
              const SizedBox(height: 20),
              _buildFieldLabel(context, 'Price (USD)'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _priceController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: '12.99',
                  filled: true,
                  fillColor:
                      Theme.of(context).colorScheme.surfaceContainerHighest,
                  border: fieldBorder,
                  enabledBorder: fieldBorder,
                  focusedBorder: fieldBorder.copyWith(
                    borderSide:
                        BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                  ),
                ),
                validator: _validatePrice,
              ),
              const SizedBox(height: 20),
              _buildFieldLabel(context, 'Thumbnail URL'),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _thumbnailController,
                    builder: (context, value, _) =>
                        _buildThumbnailPreview(context),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _thumbnailController,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        hintText: 'https://',
                        filled: true,
                        fillColor: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        border: fieldBorder,
                        enabledBorder: fieldBorder,
                        focusedBorder: fieldBorder.copyWith(
                          borderSide: BorderSide(
                              color: Theme.of(context).colorScheme.primary,
                              width: 2),
                        ),
                      ),
                      validator: _validateThumbnail,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: isSaving ? null : _submit,
                  child: isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child:
                              CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : Text(_isEdit ? 'Save Changes' : 'Create Product'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
