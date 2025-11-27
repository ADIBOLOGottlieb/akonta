import 'package:stock_management_app/data/datasources/firebase_firestore_datasource.dart';
import 'package:stock_management_app/data/repositories/stock_repository.dart';
import 'package:stock_management_app/domain/entities/stock_operation.dart';

class StockRepositoryImpl implements StockRepository {
  final FirebaseFirestoreDataSource firestoreDataSource;

  StockRepositoryImpl(this.firestoreDataSource);

  @override
  Future<void> recordOperation(StockOperation operation) {
    return firestoreDataSource.recordOperation(operation);
  }

  @override
  Future<List<StockOperation>> getHistory(String productId) {
    return firestoreDataSource.getHistory(productId);
  }

  @override
  Future<List<StockOperation>> getAllHistory() {
    return firestoreDataSource.getAllHistory();
  }
}
