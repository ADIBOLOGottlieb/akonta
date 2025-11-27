import 'package:stock_management_app/domain/entities/stock_operation.dart';

abstract class StockRepository {
  Future<void> recordOperation(StockOperation operation);
  Future<List<StockOperation>> getHistory(String productId);
  Future<List<StockOperation>> getAllHistory();
}
