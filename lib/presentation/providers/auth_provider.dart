import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stock_management_app/data/repositories/auth_repository_impl.dart';
import 'package:stock_management_app/domain/entities/user.dart';
import 'package:stock_management_app/domain/usecases/login_usecase.dart';
import 'package:stock_management_app/domain/usecases/signup_usecase.dart';
import 'package:stock_management_app/presentation/providers/common_providers.dart';

// Repositories
final authRepositoryProvider = Provider((ref) {
  final dataSource = ref.watch(authDataSourceProvider);
  return AuthRepositoryImpl(dataSource);
});

// Use cases
final loginUseCaseProvider = Provider((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return LoginUseCase(repository);
});

final signupUseCaseProvider = Provider((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return SignupUseCase(repository);
});

String _getErrorMessage(dynamic error) {
  if (error is firebase_auth.FirebaseAuthException) {
    switch (error.code) {
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return 'Authentication failed: ${error.message}';
    }
  }
  return 'An unexpected error occurred.';
}

// State
final authStateProvider = StreamProvider<User?>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.authStateChanges;
});

// Notifier for auth
class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  final LoginUseCase loginUseCase;
  final SignupUseCase signupUseCase;

  AuthNotifier(this.loginUseCase, this.signupUseCase)
    : super(const AsyncValue.data(null));

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      await loginUseCase(LoginParams(email: email, password: password));
      state = const AsyncValue.data(null);
    } catch (e) {
      state = AsyncValue.error(_getErrorMessage(e), StackTrace.current);
    }
  }

  Future<void> signup(String email, String password, String name) async {
    state = const AsyncValue.loading();
    try {
      await signupUseCase(
        SignupParams(email: email, password: password, name: name),
      );
      state = const AsyncValue.data(null);
    } catch (e) {
      state = AsyncValue.error(_getErrorMessage(e), StackTrace.current);
    }
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
      final loginUseCase = ref.watch(loginUseCaseProvider);
      final signupUseCase = ref.watch(signupUseCaseProvider);
      return AuthNotifier(loginUseCase, signupUseCase);
    });
