import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stock_management_app/data/services/export_service.dart';
import 'package:stock_management_app/presentation/providers/product_provider.dart';
import 'package:stock_management_app/presentation/providers/stock_provider.dart';

class StockOperationsScreen extends ConsumerWidget {
  StockOperationsScreen({super.key});

  final _exportService = ExportService();

  // void _showOperationForm(BuildContext context) {
  //   showDialog(
  //     context: context,
  //     builder: (context) => StockOperationFormDialog(),
  //   );
  // }

  void _showExportDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Operations'),
        content: const Text('Choose export format'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _exportOperations('excel', context, ref);
            },
            child: const Text('Excel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _exportOperations('pdf', context, ref);
            },
            child: const Text('PDF'),
          ),
        ],
      ),
    );
  }

  void _exportOperations(
    String format,
    BuildContext context,
    WidgetRef ref,
  ) async {
    final operations = ref.read(stockHistoryProvider).value ?? [];
    final products = ref.read(productsProvider).value ?? [];
    try {
      if (format == 'excel') {
        await _exportService.exportOperationsToExcel(operations, products);
      } else {
        await _exportService.exportOperationsToPdf(operations, products);
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Export completed')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Export failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(stockHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock Operations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () => _showExportDialog(context, ref),
          ),
        ],
      ),
      body: historyAsync.when(
        data: (operations) => ListView.builder(
          itemCount: operations.length,
          itemBuilder: (context, index) {
            final op = operations[index];
            return ListTile(
              title: Text('${op.type.name} ${op.quantity}'),
              subtitle: Text(op.productId),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () => _showOperationForm(context),
      //   child: const Icon(Icons.add),
      // ),
    );
  }
}
