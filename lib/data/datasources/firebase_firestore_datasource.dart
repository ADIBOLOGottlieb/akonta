import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:stock_management_app/data/datasources/hive_datasource.dart';
import 'package:stock_management_app/data/services/connectivity_service.dart';
import 'package:stock_management_app/data/services/notification_service.dart';
import 'package:stock_management_app/domain/entities/product.dart';
import 'package:stock_management_app/domain/entities/stock_operation.dart';

class FirebaseFirestoreDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ConnectivityService _connectivityService;
  final HiveDataSource _hiveDataSource;

  FirebaseFirestoreDataSource(this._connectivityService, this._hiveDataSource);

  // Products
  Future<List<Product>> getProducts() async {
    if (_connectivityService.isOnline) {
      final snapshot = await _firestore.collection('products').get();
      final products = snapshot.docs
          .map((doc) => Product.fromJson(doc.data()..['id'] = doc.id))
          .toList();
      await _hiveDataSource.syncProducts(products);
      return products;
    } else {
      return await _hiveDataSource.getProducts();
    }
  }

  Future<Product> getProduct(String id) async {
    if (_connectivityService.isOnline) {
      final doc = await _firestore.collection('products').doc(id).get();
      final product = Product.fromJson(doc.data()!..['id'] = doc.id);
      await _hiveDataSource.updateProduct(product);
      return product;
    } else {
      final product = await _hiveDataSource.getProduct(id);
      if (product != null) return product;
      throw Exception('Product not found locally');
    }
  }

  Future<void> createProduct(Product product) async {
    if (_connectivityService.isOnline) {
      final docRef = await _firestore
          .collection('products')
          .add(product.toJson());
      final newProduct = product.copyWith(id: docRef.id);
      await _hiveDataSource.updateProduct(newProduct);
    } else {
      await _hiveDataSource.createProduct(product);
    }
  }

  Future<void> updateProduct(Product product) async {
    if (_connectivityService.isOnline) {
      await _firestore
          .collection('products')
          .doc(product.id)
          .update(product.toJson());
    }
    await _hiveDataSource.updateProduct(product);
  }

  Future<void> deleteProduct(String id) async {
    if (_connectivityService.isOnline) {
      await _firestore.collection('products').doc(id).delete();
    }
    await _hiveDataSource.deleteProduct(id);
  }

  // Stock Operations
  Future<void> recordOperation(StockOperation operation) async {
    if (_connectivityService.isOnline) {
      // Update product stock
      final productDoc = _firestore
          .collection('products')
          .doc(operation.productId);
      final productSnapshot = await productDoc.get();
      final currentStock = productSnapshot.data()!['currentStock'] as int;
      final minStock = productSnapshot.data()!['minStock'] as int;
      final productName = productSnapshot.data()!['name'] as String;
      final newStock = operation.type == OperationType.in_
          ? currentStock + operation.quantity
          : currentStock - operation.quantity;

      // Validation: prevent negative stock
      if (newStock < 0) {
        throw Exception('Operation would result in negative stock');
      }

      final docRef = await _firestore
          .collection('stock_operations')
          .add(operation.toJson());
      final newOperation = operation.copyWith(id: docRef.id);
      await productDoc.update({'currentStock': newStock});

      // Update local
      final updatedProduct = Product.fromJson(
        productSnapshot.data()!..['currentStock'] = newStock,
      );
      await _hiveDataSource.updateProduct(updatedProduct);
      await _hiveDataSource.recordOperation(newOperation);

      // Check for low stock alert (only for stock exit operations)
      if (operation.type == OperationType.out && newStock <= minStock) {
        await NotificationService().sendLowStockNotification(
          productName,
          newStock,
          minStock,
        );
      }
    } else {
      await _hiveDataSource.recordOperation(operation);
    }
  }

  Future<List<StockOperation>> getHistory(String productId) async {
    if (_connectivityService.isOnline) {
      final snapshot = await _firestore
          .collection('stock_operations')
          .where('productId', isEqualTo: productId)
          .orderBy('timestamp', descending: true)
          .get();
      final operations = snapshot.docs
          .map((doc) => StockOperation.fromJson(doc.data()..['id'] = doc.id))
          .toList();
      await _hiveDataSource.syncOperations(operations);
      return operations;
    } else {
      return await _hiveDataSource.getHistory(productId);
    }
  }

  Future<List<StockOperation>> getAllHistory() async {
    if (_connectivityService.isOnline) {
      final snapshot = await _firestore
          .collection('stock_operations')
          .orderBy('timestamp', descending: true)
          .get();
      final operations = snapshot.docs
          .map((doc) => StockOperation.fromJson(doc.data()..['id'] = doc.id))
          .toList();
      await _hiveDataSource.syncOperations(operations);
      return operations;
    } else {
      return await _hiveDataSource.getAllHistory();
    }
  }

  Future<void> syncPendingOperations() async {
    if (!_connectivityService.isOnline) return;

    final pendingOperations = await _hiveDataSource.getUnsyncedOperations();
    for (final operation in pendingOperations) {
      // For simplicity, assume all local operations need to be synced
      // In a real app, check if already synced
      try {
        await recordOperation(
          operation,
        ); // This will handle remote and update local with ID
      } catch (e) {
        // Handle conflicts or errors
        print('Failed to sync operation: $e');
      }
    }
  }
}
