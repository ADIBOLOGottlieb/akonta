import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stock_management_app/data/repositories/product_repository_impl.dart';
import 'package:stock_management_app/domain/entities/product.dart';
import 'package:stock_management_app/presentation/providers/common_providers.dart';

// Repositories
final productRepositoryProvider = Provider((ref) {
  final dataSource = ref.watch(firestoreDataSourceProvider);
  return ProductRepositoryImpl(dataSource);
});

// State
final productsProvider =
    StateNotifierProvider<ProductsNotifier, AsyncValue<List<Product>>>((ref) {
      final repository = ref.watch(productRepositoryProvider);
      return ProductsNotifier(repository);
    });

class ProductsNotifier extends StateNotifier<AsyncValue<List<Product>>> {
  final ProductRepositoryImpl repository;

  ProductsNotifier(this.repository) : super(const AsyncValue.loading()) {
    loadProducts();
  }

  Future<void> loadProducts() async {
    state = const AsyncValue.loading();
    try {
      final products = await repository.getProducts();
      state = AsyncValue.data(products);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> addProduct(Product product) async {
    try {
      await repository.createProduct(product);
      loadProducts(); // Reload
    } catch (e) {
      // Handle error
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      await repository.updateProduct(product);
      loadProducts();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await repository.deleteProduct(id);
      loadProducts();
    } catch (e) {
      // Handle error
    }
  }
}
