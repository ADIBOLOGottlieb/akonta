import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stock_management_app/data/repositories/stock_repository_impl.dart';
import 'package:stock_management_app/domain/entities/stock_operation.dart';
import 'package:stock_management_app/presentation/providers/common_providers.dart';

// Repositories (reuse firestoreDataSourceProvider from product_provider)
final stockRepositoryProvider = Provider((ref) {
  final dataSource = ref.watch(firestoreDataSourceProvider);
  return StockRepositoryImpl(dataSource);
});

// State
final stockHistoryProvider =
    StateNotifierProvider<StockNotifier, AsyncValue<List<StockOperation>>>((
      ref,
    ) {
      final repository = ref.watch(stockRepositoryProvider);
      return StockNotifier(repository);
    });

class StockNotifier extends StateNotifier<AsyncValue<List<StockOperation>>> {
  final StockRepositoryImpl repository;

  StockNotifier(this.repository) : super(const AsyncValue.loading()) {
    loadHistory();
  }

  Future<void> loadHistory() async {
    state = const AsyncValue.loading();
    try {
      final history = await repository.getAllHistory();
      state = AsyncValue.data(history);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> recordOperation(StockOperation operation) async {
    try {
      await repository.recordOperation(operation);
      loadHistory(); // Reload
    } catch (e) {
      // Handle error
    }
  }
}
