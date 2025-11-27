import 'package:stock_management_app/data/repositories/auth_repository.dart';
import 'package:stock_management_app/domain/usecases/usecase.dart';

class LoginParams {
  final String email;
  final String password;

  LoginParams({required this.email, required this.password});
}

class LoginUseCase implements UseCase<void, LoginParams> {
  final AuthRepository authRepository;

  LoginUseCase(this.authRepository);

  @override
  Future<void> call(LoginParams params) async {
    await authRepository.login(params.email, params.password);
  }
}
