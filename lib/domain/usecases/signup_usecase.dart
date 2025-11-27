import 'package:stock_management_app/data/repositories/auth_repository.dart';
import 'package:stock_management_app/domain/usecases/usecase.dart';

class SignupParams {
  final String email;
  final String password;
  final String name;

  SignupParams({
    required this.email,
    required this.password,
    required this.name,
  });
}

class SignupUseCase implements UseCase<void, SignupParams> {
  final AuthRepository authRepository;

  SignupUseCase(this.authRepository);

  @override
  Future<void> call(SignupParams params) async {
    await authRepository.signup(params.email, params.password, params.name);
  }
}
