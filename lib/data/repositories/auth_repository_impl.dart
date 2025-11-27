import 'package:stock_management_app/data/datasources/firebase_auth_datasource.dart';
import 'package:stock_management_app/data/repositories/auth_repository.dart';
import 'package:stock_management_app/domain/entities/user.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDataSource authDataSource;

  AuthRepositoryImpl(this.authDataSource);

  @override
  Future<User?> login(String email, String password) {
    return authDataSource.login(email, password);
  }

  @override
  Future<User?> signup(String email, String password, String name) {
    return authDataSource.signup(email, password, name);
  }

  @override
  Future<void> logout() {
    return authDataSource.logout();
  }

  @override
  Stream<User?> get authStateChanges => authDataSource.authStateChanges;
}
