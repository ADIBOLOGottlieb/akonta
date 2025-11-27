import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stock_management_app/data/datasources/firebase_auth_datasource.dart';
import 'package:stock_management_app/data/datasources/firebase_firestore_datasource.dart';
import 'package:stock_management_app/data/datasources/hive_datasource.dart';
import 'package:stock_management_app/data/services/connectivity_service.dart';

// Common data sources
final authDataSourceProvider = Provider((ref) => FirebaseAuthDataSource());
final connectivityServiceProvider = Provider((ref) => ConnectivityService());
final hiveDataSourceProvider = Provider((ref) => HiveDataSource());
final firestoreDataSourceProvider = Provider(
  (ref) => FirebaseFirestoreDataSource(
    ref.read(connectivityServiceProvider),
    ref.read(hiveDataSourceProvider),
  ),
);

// Connectivity status
final connectivityStatusProvider = StreamProvider<bool>((ref) {
  final connectivityService = ref.watch(connectivityServiceProvider);
  return connectivityService.isOnlineStream;
});
