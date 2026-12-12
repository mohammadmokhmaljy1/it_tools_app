import 'package:it_tools_app/core/errors/failure.dart';
import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/auth/domain/entities/auth_entities.dart';
import 'package:it_tools_app/features/auth/domain/repositories/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  static const Duration _simulatedDelay = Duration(milliseconds: 600);
  static const String demoOtpCode = '123456';

  static const List<University> _syrianUniversities = [
    University(id: 'uni-1', name: 'جامعة حلب'),
    University(id: 'uni-2', name: 'جامعة الشهباء الخاصة'),
    University(id: 'uni-3', name: 'جامعة الاتحاد الخاصة'),
    University(id: 'uni-4', name: 'جامعة قرطبة الخاصة'),
    University(id: 'uni-5', name: 'جامعة إيبلا الخاصة'),
    University(id: 'uni-6', name: 'الجامعة العربية الخاصة للعلوم والتكنولوجيا'),
    University(id: 'uni-7', name: 'الجامعة الدولية للعلوم والتكنولوجيا'),
    University(id: 'uni-8', name: 'جامعة الشام الخاصة'),
    University(id: 'uni-9', name: 'معهد حلب التقاني'),
  ];

  AppUser? _currentUser;

  AuthTokens _buildDemoTokens() => const AuthTokens(
    accessToken: 'fake_access_token_it_tools_2026',
    refreshToken: 'fake_refresh_token_it_tools_2026',
  );

  University? _findUniversity(String? universityId) {
    if (universityId == null || universityId.trim().isEmpty) return null;
    for (final uni in _syrianUniversities) {
      if (uni.id == universityId) return uni;
    }
    return _syrianUniversities.first;
  }

  @override
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_simulatedDelay);

    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty ||
        !trimmedEmail.contains('@') ||
        password.trim().length < 6 ||
        password == 'wrong') {
      return const Error(
        UnauthorizedFailure(
          code: 'INVALID_CREDENTIALS',
          message: 'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
        ),
      );
    }

    final user = AppUser(
      id: 'user-demo-1',
      name: _currentUser?.name ?? 'بيان العيسى',
      email: trimmedEmail,
      phone: _currentUser?.phone ?? '0933123456',
      university: _currentUser?.university ?? _syrianUniversities.first,
      emailVerified: true,
      pickupOnly: _currentUser?.pickupOnly ?? false,
    );
    _currentUser = user;

    return Success((user: user, tokens: _buildDemoTokens()));
  }

  @override
  Future<Result<AuthSession>> loginWithGoogle({required String idToken}) async {
    await Future<void>.delayed(_simulatedDelay);

    if (idToken.trim().isEmpty) {
      return const Error(
        UnauthorizedFailure(
          code: 'INVALID_GOOGLE_TOKEN',
          message: 'تعذّر التحقق من حساب Google.',
        ),
      );
    }

    final user = AppUser(
      id: 'user-google-1',
      name: 'مستخدم Google',
      email: 'student.it@gmail.com',
      phone: '0944112233',
      university: _syrianUniversities.first,
      emailVerified: true,
    );
    _currentUser = user;

    return Success((user: user, tokens: _buildDemoTokens()));
  }

  @override
  Future<Result<AppUser>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    String? universityId,
  }) async {
    await Future<void>.delayed(_simulatedDelay);

    final selectedUniversity = _findUniversity(universityId);
    final user = AppUser(
      id: 'user-registered-1',
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      university: selectedUniversity,
      emailVerified: false,
      pickupOnly: selectedUniversity == null,
    );
    _currentUser = user;

    return Success(user);
  }

  @override
  Future<Result<AuthSession>> verifyEmail({
    required String email,
    required String code,
  }) async {
    await Future<void>.delayed(_simulatedDelay);

    if (code.trim() != demoOtpCode) {
      return const Error(
        ValidationFailure(
          code: 'INVALID_OTP',
          message: 'رمز التحقق غير صحيح. استخدم الرمز التجريبي 123456.',
        ),
      );
    }

    final verifiedUser =
        (_currentUser ??
                AppUser(
                  id: 'user-verified-1',
                  name: 'بيان العيسى',
                  email: email.trim(),
                  phone: '0933123456',
                  university: _syrianUniversities.first,
                ))
            .copyWith(email: email.trim(), emailVerified: true);

    _currentUser = verifiedUser;
    return Success((user: verifiedUser, tokens: _buildDemoTokens()));
  }

  @override
  Future<Result<void>> resendCode({required String email}) async {
    await Future<void>.delayed(_simulatedDelay);
    return const Success(null);
  }

  @override
  Future<Result<void>> forgotPassword({required String email}) async {
    await Future<void>.delayed(_simulatedDelay);
    if (!email.trim().contains('@')) {
      return const Error(
        ValidationFailure(
          code: 'INVALID_EMAIL',
          message: 'يرجى إدخال بريد إلكتروني صحيح.',
        ),
      );
    }
    return const Success(null);
  }

  @override
  Future<Result<void>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await Future<void>.delayed(_simulatedDelay);
    if (code.trim() != demoOtpCode) {
      return const Error(
        ValidationFailure(
          code: 'INVALID_OTP',
          message: 'رمز إعادة التعيين غير صحيح.',
        ),
      );
    }
    return const Success(null);
  }

  @override
  Future<Result<void>> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _currentUser = null;
    return const Success(null);
  }

  @override
  Future<Result<AppUser>> getMe() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final user = _currentUser;
    if (user == null) {
      return const Error(
        UnauthorizedFailure(
          code: 'UNAUTHENTICATED',
          message: 'لا توجد جلسة مستخدم نشطة حالياً.',
        ),
      );
    }
    return Success(user);
  }

  @override
  Future<Result<List<University>>> getUniversities() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return const Success(_syrianUniversities);
  }
}
