import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/auth/domain/entities/auth_entities.dart';
import 'package:it_tools_app/features/auth/domain/repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _repository;
  const LoginUseCase(this._repository);

  Future<Result<AuthSession>> call({
    required String email,
    required String password,
  }) => _repository.login(email: email, password: password);
}

class LoginWithGoogleUseCase {
  final AuthRepository _repository;
  const LoginWithGoogleUseCase(this._repository);

  Future<Result<AuthSession>> call({required String idToken}) =>
      _repository.loginWithGoogle(idToken: idToken);
}

class RegisterUseCase {
  final AuthRepository _repository;
  const RegisterUseCase(this._repository);

  Future<Result<AppUser>> call({
    required String name,
    required String email,
    required String phone,
    required String password,
    String? universityId,
  }) => _repository.register(
    name: name,
    email: email,
    phone: phone,
    password: password,
    universityId: universityId,
  );
}

class VerifyEmailUseCase {
  final AuthRepository _repository;
  const VerifyEmailUseCase(this._repository);

  Future<Result<AuthSession>> call({
    required String email,
    required String code,
  }) => _repository.verifyEmail(email: email, code: code);
}

class ResendCodeUseCase {
  final AuthRepository _repository;
  const ResendCodeUseCase(this._repository);

  Future<Result<void>> call({required String email}) =>
      _repository.resendCode(email: email);
}

class ForgotPasswordUseCase {
  final AuthRepository _repository;
  const ForgotPasswordUseCase(this._repository);

  Future<Result<void>> call({required String email}) =>
      _repository.forgotPassword(email: email);
}

class ResetPasswordUseCase {
  final AuthRepository _repository;
  const ResetPasswordUseCase(this._repository);

  Future<Result<void>> call({
    required String email,
    required String code,
    required String newPassword,
  }) => _repository.resetPassword(
    email: email,
    code: code,
    newPassword: newPassword,
  );
}

class LogoutUseCase {
  final AuthRepository _repository;
  const LogoutUseCase(this._repository);

  Future<Result<void>> call() => _repository.logout();
}

class GetMeUseCase {
  final AuthRepository _repository;
  const GetMeUseCase(this._repository);

  Future<Result<AppUser>> call() => _repository.getMe();
}

class GetUniversitiesUseCase {
  final AuthRepository _repository;
  const GetUniversitiesUseCase(this._repository);

  Future<Result<List<University>>> call() => _repository.getUniversities();
}
