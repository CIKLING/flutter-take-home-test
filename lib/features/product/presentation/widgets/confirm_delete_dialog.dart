import 'package:flutter/material.dart';
import 'package:take_home_test_app/features/product/domain/entities/product.dart';

/// Shows a delete confirmation dialog and returns whether the user
/// confirmed the deletion.
Future<bool> showDeleteConfirmation(
  BuildContext context,
  Product product,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Delete product?'),
        content: Text(
          'Are you sure you want to delete "${product.title}"? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
