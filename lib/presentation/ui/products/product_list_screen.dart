import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stock_management_app/domain/entities/product.dart';
import 'package:stock_management_app/presentation/providers/product_provider.dart';
import 'package:stock_management_app/presentation/ui/products/product_form_dialog.dart';

class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error: $error'),
              ElevatedButton(
                onPressed: () =>
                    ref.read(productsProvider.notifier).loadProducts(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (products) => products.isEmpty
            ? const Center(child: Text('No products found'))
            : ListView.builder(
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  return ListTile(
                    title: Text(product.name),
                    subtitle: Text(
                      '${product.description}\nStock: ${product.currentStock} | Price: \$${product.price}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _showProductFormDialog(product),
                    ),
                    onTap: () => _showProductFormDialog(product),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showProductFormDialog(null),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showProductFormDialog(Product? product) {
    showDialog(
      context: context,
      builder: (context) => ProductFormDialog(product: product),
    );
  }
}
