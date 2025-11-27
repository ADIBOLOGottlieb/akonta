import 'package:stock_management_app/domain/entities/user.dart';

abstract class AuthRepository {
  Future<User?> login(String email, String password);
  Future<User?> signup(String email, String password, String name);
  Future<void> logout();
  Stream<User?> get authStateChanges;
}
