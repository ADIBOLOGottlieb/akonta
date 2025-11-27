import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stock_management_app/domain/entities/product.dart';
import 'package:stock_management_app/domain/entities/stock_operation.dart';
import 'package:stock_management_app/presentation/providers/product_provider.dart';
import 'package:stock_management_app/presentation/providers/stock_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);
    final historyAsync = ref.watch(stockHistoryProvider);

    return productsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Error: $error')),
      data: (products) {
        return historyAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
          data: (history) {
            final stats = _computeStats(products, history);
            return _buildDashboard(context, stats);
          },
        );
      },
    );
  }

  Map<String, dynamic> _computeStats(
    List<Product> products,
    List<StockOperation> history,
  ) {
    final totalProducts = products.length;
    final totalQuantity = products.fold<int>(
      0,
      (sum, p) => sum + p.currentStock,
    );
    final totalValue = products.fold<double>(
      0,
      (sum, p) => sum + (p.price * p.currentStock),
    );
    final lowStockCount = products
        .where((p) => p.currentStock < p.minStock)
        .length;
    final recentOperations = history.take(5).toList();

    return {
      'totalProducts': totalProducts,
      'totalQuantity': totalQuantity,
      'totalValue': totalValue,
      'lowStockCount': lowStockCount,
      'recentOperations': recentOperations,
    };
  }

  Widget _buildDashboard(BuildContext context, Map<String, dynamic> stats) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Dashboard',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildStatCard(
                'Total Products',
                stats['totalProducts'].toString(),
                Icons.inventory,
              ),
              _buildStatCard(
                'Total Stock Quantity',
                stats['totalQuantity'].toString(),
                Icons.storage,
              ),
              _buildStatCard(
                'Total Stock Value',
                '\$${stats['totalValue'].toStringAsFixed(2)}',
                Icons.attach_money,
              ),
              _buildStatCard(
                'Low Stock Items',
                stats['lowStockCount'].toString(),
                Icons.warning,
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Stock Distribution by Category',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 200,
            child: _buildCategoryChart(
              stats['recentOperations'] as List<StockOperation>,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Recent Stock Operations',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ..._buildRecentOperations(
            stats['recentOperations'] as List<StockOperation>,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.blue),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChart(List<StockOperation> operations) {
    // Simple bar chart for operation types
    final inCount = operations.where((o) => o.type == OperationType.in_).length;
    final outCount = operations
        .where((o) => o.type == OperationType.out)
        .length;

    return BarChart(
      BarChartData(
        barGroups: [
          BarChartGroupData(
            x: 0,
            barRods: [
              BarChartRodData(toY: inCount.toDouble(), color: Colors.green),
            ],
          ),
          BarChartGroupData(
            x: 1,
            barRods: [
              BarChartRodData(toY: outCount.toDouble(), color: Colors.red),
            ],
          ),
        ],
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                switch (value.toInt()) {
                  case 0:
                    return const Text('In');
                  case 1:
                    return const Text('Out');
                  default:
                    return const Text('');
                }
              },
            ),
          ),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
        ),
      ),
    );
  }

  List<Widget> _buildRecentOperations(List<StockOperation> operations) {
    return operations.map((op) {
      return Card(
        child: ListTile(
          leading: Icon(
            op.type == OperationType.in_
                ? Icons.add_circle
                : Icons.remove_circle,
            color: op.type == OperationType.in_ ? Colors.green : Colors.red,
          ),
          title: Text('${op.type.name} ${op.quantity} units'),
          subtitle: Text(
            '${op.reason} - ${op.timestamp.toString().split(' ')[0]}',
          ),
        ),
      );
    }).toList();
  }
}
