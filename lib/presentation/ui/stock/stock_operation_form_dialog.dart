import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stock_management_app/domain/entities/product.dart';
import 'package:stock_management_app/domain/entities/stock_operation.dart';
import 'package:stock_management_app/domain/entities/user.dart';
import 'package:stock_management_app/presentation/providers/auth_provider.dart';
import 'package:stock_management_app/presentation/providers/product_provider.dart';
import 'package:stock_management_app/presentation/providers/stock_provider.dart';

class StockOperationFormDialog extends ConsumerStatefulWidget {
  const StockOperationFormDialog({super.key});

  @override
  ConsumerState<StockOperationFormDialog> createState() =>
      _StockOperationFormDialogState();
}

class _StockOperationFormDialogState
    extends ConsumerState<StockOperationFormDialog> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedProductId;
  OperationType? _selectedType;
  final _quantityController = TextEditingController();
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _quantityController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);

    return AlertDialog(
      title: const Text('Record Stock Operation'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              productsAsync.when(
                data: (products) => DropdownButtonFormField<String>(
                  value: _selectedProductId,
                  decoration: const InputDecoration(labelText: 'Product'),
                  items: products.map((product) {
                    return DropdownMenuItem(
                      value: product.id,
                      child: Text(product.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedProductId = value;
                    });
                  },
                  validator: (value) => value == null ? 'Required' : null,
                ),
                loading: () => const CircularProgressIndicator(),
                error: (error, _) => Text('Error loading products: $error'),
              ),
              DropdownButtonFormField<OperationType>(
                value: _selectedType,
                decoration: const InputDecoration(labelText: 'Operation Type'),
                items: OperationType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.name == 'in_' ? 'Stock In' : 'Stock Out'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedType = value;
                  });
                },
                validator: (value) => value == null ? 'Required' : null,
              ),
              TextFormField(
                controller: _quantityController,
                decoration: const InputDecoration(labelText: 'Quantity'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Required';
                  if (int.tryParse(value!) == null) return 'Invalid number';
                  return null;
                },
              ),
              TextFormField(
                controller: _reasonController,
                decoration: const InputDecoration(labelText: 'Reason'),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Required' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      final user = ref.read(authStateProvider).value;
      if (user == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('User not authenticated')));
        return;
      }

      final operation = StockOperation(
        id: '', // Will be set by repository
        productId: _selectedProductId!,
        type: _selectedType!,
        quantity: int.parse(_quantityController.text),
        reason: _reasonController.text,
        userId: user.uid,
        timestamp: DateTime.now(),
      );

      ref.read(stockHistoryProvider.notifier).recordOperation(operation);
      Navigator.of(context).pop();
    }
  }
}
