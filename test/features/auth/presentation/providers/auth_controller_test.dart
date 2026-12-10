import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:it_tools_app/core/network/dio_client.dart';
import 'package:it_tools_app/core/storage/token_storage.dart';
import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/auth/domain/entities/auth_entities.dart';
import 'package:it_tools_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:it_tools_app/features/auth/presentation/providers/auth_controller.dart';
import 'package:it_tools_app/features/auth/presentation/providers/auth_providers.dart';

class _FakeTokenStorage implements TokenStorage {
  String? _access;
  String? _refresh;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _access = accessToken;
    _refresh = refreshToken;
  }

  @override
  Future<String?> readAccessToken() async => _access;

  @override
  Future<String?> readRefreshToken() async => _refresh;

  @override
  Future<void> clear() async {
    _access = null;
    _refresh = null;
  }
}

class _FakeAuthRepository implements AuthRepository {
  final AuthSession session;
  _FakeAuthRepository(this.session);

  @override
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  }) async => Success(session);

  @override
  Future<Result<void>> logout() async => const Success(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const testUser = AppUser(
    id: '1',
    name: 'Test User',
    email: 'test@example.com',
    phone: '0999999999',
  );
  const AuthSession testSession = (
    user: testUser,
    tokens: AuthTokens(accessToken: 'acc_123', refreshToken: 'ref_123'),
  );

  test('يبدأ كـ guest، ويتحول إلى authenticated عند الدخول، ويعود لـ guest عند الخروج', () async {
    final fakeStorage = _FakeTokenStorage();
    final fakeRepo = _FakeAuthRepository(testSession);

    final container = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(fakeStorage),
        authRepositoryProvider.overrideWithValue(fakeRepo),
      ],
    );
    addTearDown(container.dispose);

    // 1. الحالة الابتدائية: زائر
    expect(container.read(authControllerProvider), const AuthState.guest());

    // 2. تسجيل دخول ناجح -> authenticated + حفظ التوكن
    final loginResult = await container
        .read(authControllerProvider.notifier)
        .login(email: 'bayan@example.com', password: 'Password123!');

    expect(loginResult, isA<Success<AuthSession>>());
    expect(
      container.read(authControllerProvider),
      AuthState.authenticated(testUser),
    );
    expect(await fakeStorage.readAccessToken(), 'acc_123');

    // 3. تسجيل الخروج -> guest + مسح التوكن
    await container.read(authControllerProvider.notifier).logout();

    expect(container.read(authControllerProvider), const AuthState.guest());
    expect(await fakeStorage.readAccessToken(), isNull);
  });
}
