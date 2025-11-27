import 'package:stock_management_app/data/datasources/firebase_firestore_datasource.dart';
import 'package:stock_management_app/data/repositories/product_repository.dart';
import 'package:stock_management_app/domain/entities/product.dart';

class ProductRepositoryImpl implements ProductRepository {
  final FirebaseFirestoreDataSource firestoreDataSource;

  ProductRepositoryImpl(this.firestoreDataSource);

  @override
  Future<List<Product>> getProducts() {
    return firestoreDataSource.getProducts();
  }

  @override
  Future<Product> getProduct(String id) {
    return firestoreDataSource.getProduct(id);
  }

  @override
  Future<void> createProduct(Product product) {
    return firestoreDataSource.createProduct(product);
  }

  @override
  Future<void> updateProduct(Product product) {
    return firestoreDataSource.updateProduct(product);
  }

  @override
  Future<void> deleteProduct(String id) {
    return firestoreDataSource.deleteProduct(id);
  }
}
