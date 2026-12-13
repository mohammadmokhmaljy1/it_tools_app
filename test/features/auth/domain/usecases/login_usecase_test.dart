import 'package:flutter_test/flutter_test.dart';
import 'package:it_tools_app/core/errors/failure.dart';
import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/auth/data/repositories/fake_auth_repository.dart';
import 'package:it_tools_app/features/auth/domain/usecases/auth_usecases.dart';

void main() {
  late FakeAuthRepository repository;
  late LoginUseCase loginUseCase;
  late VerifyEmailUseCase verifyEmailUseCase;
  late GetUniversitiesUseCase getUniversitiesUseCase;

  setUp(() {
    repository = FakeAuthRepository();
    loginUseCase = LoginUseCase(repository);
    verifyEmailUseCase = VerifyEmailUseCase(repository);
    getUniversitiesUseCase = GetUniversitiesUseCase(repository);
  });

  group('Auth Domain UseCases with FakeAuthRepository', () {
    test(
      'LoginUseCase returns Success with user and tokens on valid credentials',
      () async {
        final result = await loginUseCase(
          email: 'bayan@it-tools.sy',
          password: 'password123',
        );

        expect(result, isA<Success>());
        result.when(
          success: (session) {
            expect(session.user.email, 'bayan@it-tools.sy');
            expect(session.tokens.accessToken, isNotEmpty);
          },
          error: (_) => fail('Expected Success result'),
        );
      },
    );

    test(
      'LoginUseCase returns INVALID_CREDENTIALS error when password is wrong',
      () async {
        final result = await loginUseCase(
          email: 'bayan@it-tools.sy',
          password: 'wrong',
        );

        expect(result, isA<Error>());
        result.when(
          success: (_) => fail('Expected Error result'),
          error: (failure) {
            expect(failure, isA<UnauthorizedFailure>());
            expect(failure.code, 'INVALID_CREDENTIALS');
          },
        );
      },
    );

    test('VerifyEmailUseCase accepts demo OTP code 123456', () async {
      final result = await verifyEmailUseCase(
        email: 'bayan@it-tools.sy',
        code: '123456',
      );

      expect(result, isA<Success>());
    });

    test(
      'GetUniversitiesUseCase returns all 9 official educational institutions',
      () async {
        final result = await getUniversitiesUseCase();

        result.when(
          success: (universities) => expect(universities.length, 9),
          error: (_) => fail('Expected 9 universities'),
        );
      },
    );
  });
}
