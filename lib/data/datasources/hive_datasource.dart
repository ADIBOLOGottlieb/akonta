import 'package:hive_flutter/hive_flutter.dart';
import 'package:stock_management_app/data/services/notification_service.dart';
import 'package:stock_management_app/domain/entities/product.dart';
import 'package:stock_management_app/domain/entities/stock_operation.dart';

class HiveDataSource {
  static const String _productsBoxName = 'products';
  static const String _operationsBoxName = 'stock_operations';

  late Box<Product> _productsBox;
  late Box<StockOperation> _operationsBox;

  Future<void> init() async {
    _productsBox = await Hive.openBox<Product>(_productsBoxName);
    _operationsBox = await Hive.openBox<StockOperation>(_operationsBoxName);
  }

  // Products
  Future<List<Product>> getProducts() async {
    return _productsBox.values.toList();
  }

  Future<Product?> getProduct(String id) async {
    return _productsBox.get(id);
  }

  Future<void> createProduct(Product product) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString(); // Generate ID
    final newProduct = product.copyWith(id: id);
    await _productsBox.put(id, newProduct);
  }

  Future<void> updateProduct(Product product) async {
    if (product.id != null) {
      await _productsBox.put(product.id!, product);
    }
  }

  Future<void> deleteProduct(String id) async {
    await _productsBox.delete(id);
  }

  // Stock Operations
  Future<void> recordOperation(StockOperation operation) async {
    // Update product stock locally
    final product = await getProduct(operation.productId);
    if (product != null) {
      final currentStock = product.currentStock;
      final minStock = product.minStock;
      final newStock = operation.type == OperationType.in_
          ? currentStock + operation.quantity
          : currentStock - operation.quantity;

      // Validation: prevent negative stock
      if (newStock < 0) {
        throw Exception('Operation would result in negative stock');
      }

      final updatedProduct = product.copyWith(currentStock: newStock);
      await updateProduct(updatedProduct);

      // Check for low stock alert (only for stock exit operations)
      if (operation.type == OperationType.out && newStock <= minStock) {
        await NotificationService().sendLowStockNotification(
          product.name,
          newStock,
          minStock,
        );
      }
    }

    // Store operation
    await _operationsBox.put(operation.id, operation);
  }

  Future<List<StockOperation>> getHistory(String productId) async {
    return _operationsBox.values
        .where((op) => op.productId == productId)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<List<StockOperation>> getAllHistory() async {
    return _operationsBox.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  // Sync helpers
  Future<void> syncProducts(List<Product> products) async {
    await _productsBox.clear();
    for (final product in products) {
      if (product.id != null) {
        await _productsBox.put(product.id!, product);
      }
    }
  }

  Future<void> syncOperations(List<StockOperation> operations) async {
    await _operationsBox.clear();
    for (final operation in operations) {
      await _operationsBox.put(operation.id, operation);
    }
  }

  Future<List<StockOperation>> getUnsyncedOperations() async {
    // For simplicity, assume all local operations are unsynced
    // In a real app, you'd have a flag
    return _operationsBox.values.toList();
  }
}
