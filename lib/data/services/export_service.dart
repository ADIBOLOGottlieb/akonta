import 'dart:io';
import 'package:excel/excel.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:stock_management_app/domain/entities/product.dart';
import 'package:stock_management_app/domain/entities/stock_operation.dart';

class ExportService {
  Future<bool> _requestStoragePermission() async {
    if (Platform.isAndroid) {
      var status = await Permission.storage.status;
      if (!status.isGranted) {
        status = await Permission.storage.request();
      }
      return status.isGranted;
    }
    return true; // iOS doesn't require permission for app documents
  }

  Future<String?> _getDownloadPath() async {
    Directory? directory;
    if (Platform.isAndroid) {
      directory = await getExternalStorageDirectory();
      directory ??= await getApplicationDocumentsDirectory();
    } else {
      directory = await getApplicationDocumentsDirectory();
    }
    return directory?.path;
  }

  Future<void> exportProductsToExcel(List<Product> products) async {
    if (!await _requestStoragePermission()) return;

    final excel = Excel.createExcel();
    final sheet = excel['Products'];

    // Headers
    sheet.appendRow([
      'Name',
      'SKU',
      'Category',
      'Current Stock',
      'Min Stock',
      'Price',
      'Total Value',
    ]);

    // Data
    for (final product in products) {
      final totalValue = product.price * product.currentStock;
      sheet.appendRow([
        product.name,
        product.sku,
        product.category,
        product.currentStock,
        product.minStock,
        product.price,
        totalValue,
      ]);
    }

    final path = await _getDownloadPath();
    if (path != null) {
      final file = File('$path/products_export.xlsx');
      await file.writeAsBytes(excel.encode()!);
    }
  }

  Future<void> exportProductsToPdf(List<Product> products) async {
    if (!await _requestStoragePermission()) return;

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.TableHelper.fromTextArray(
            headers: [
              'Name',
              'SKU',
              'Category',
              'Current Stock',
              'Min Stock',
              'Price',
              'Total Value',
            ],
            data: products.map((product) {
              final totalValue = product.price * product.currentStock;
              return [
                product.name,
                product.sku,
                product.category,
                product.currentStock.toString(),
                product.minStock.toString(),
                product.price.toString(),
                totalValue.toString(),
              ];
            }).toList(),
          );
        },
      ),
    );

    final path = await _getDownloadPath();
    if (path != null) {
      final file = File('$path/products_export.pdf');
      await file.writeAsBytes(await pdf.save());
    }
  }

  Future<void> exportOperationsToExcel(
    List<StockOperation> operations,
    List<Product> products,
  ) async {
    if (!await _requestStoragePermission()) return;

    final productMap = {for (final p in products) p.id: p.name};

    final excel = Excel.createExcel();
    final sheet = excel['Operations'];

    // Headers
    sheet.appendRow([
      'Date',
      'Product Name',
      'Operation Type',
      'Quantity',
      'Reason',
      'User',
    ]);

    // Data
    for (final op in operations) {
      final productName = productMap[op.productId] ?? op.productId;
      sheet.appendRow([
        op.timestamp.toString().split(' ')[0], // Date only
        productName,
        op.type.name,
        op.quantity,
        op.reason,
        op.userId,
      ]);
    }

    final path = await _getDownloadPath();
    if (path != null) {
      final file = File('$path/operations_export.xlsx');
      await file.writeAsBytes(excel.encode()!);
    }
  }

  Future<void> exportOperationsToPdf(
    List<StockOperation> operations,
    List<Product> products,
  ) async {
    if (!await _requestStoragePermission()) return;

    final productMap = {for (final p in products) p.id: p.name};

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.TableHelper.fromTextArray(
            headers: [
              'Date',
              'Product Name',
              'Operation Type',
              'Quantity',
              'Reason',
              'User',
            ],
            data: operations.map((op) {
              final productName = productMap[op.productId] ?? op.productId;
              return [
                op.timestamp.toString().split(' ')[0],
                productName,
                op.type.name,
                op.quantity.toString(),
                op.reason,
                op.userId,
              ];
            }).toList(),
          );
        },
      ),
    );

    final path = await _getDownloadPath();
    if (path != null) {
      final file = File('$path/operations_export.pdf');
      await file.writeAsBytes(await pdf.save());
    }
  }
}
