import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/auth/domain/entities/auth_entities.dart';

typedef AuthSession = ({AppUser user, AuthTokens tokens});

abstract interface class AuthRepository {
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  });

  Future<Result<AuthSession>> loginWithGoogle({required String idToken});

  Future<Result<AppUser>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    String? universityId,
  });

  Future<Result<AuthSession>> verifyEmail({
    required String email,
    required String code,
  });

  Future<Result<void>> resendCode({required String email});

  Future<Result<void>> forgotPassword({required String email});

  Future<Result<void>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });

  Future<Result<void>> logout();

  Future<Result<AppUser>> getMe();

  Future<Result<List<University>>> getUniversities();
}
