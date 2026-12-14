import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:it_tools_app/core/auth/auth_status_provider.dart';
import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/auth/domain/entities/auth_entities.dart';
import 'package:it_tools_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:it_tools_app/features/auth/presentation/providers/auth_providers.dart';

part 'auth_controller.freezed.dart';

@freezed
sealed class AuthState with _$AuthState {
  const AuthState._();

  const factory AuthState.guest() = _Guest;
  const factory AuthState.authenticated(AppUser user) = _Authenticated;

  bool get isAuthenticated => this is _Authenticated;
  bool get isGuest => this is _Guest;
  AppUser? get currentUser => switch (this) {
    _Authenticated(:final user) => user,
    _Guest() => null,
  };
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    ref.keepAlive();

    final statusNotifier = ref.watch(authStatusProvider);
    void onStatusChanged() {
      if (statusNotifier.isGuest && state.isAuthenticated) {
        state = const AuthState.guest();
      }
    }

    statusNotifier.addListener(onStatusChanged);
    ref.onDispose(() => statusNotifier.removeListener(onStatusChanged));

    return const AuthState.guest();
  }

  Future<void> _persistAndAuthenticate(AuthSession session) async {
    await ref
        .read(authStatusProvider)
        .setAuthenticated(
          accessToken: session.tokens.accessToken,
          refreshToken: session.tokens.refreshToken,
        );
    state = AuthState.authenticated(session.user);
  }

  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  }) async {
    final result = await ref.read(loginUseCaseProvider)(
      email: email,
      password: password,
    );
    if (result case Success<AuthSession>(:final data)) {
      await _persistAndAuthenticate(data);
      ref.read(isGoogleAccountProvider.notifier).set(false);
    }
    return result;
  }

  Future<Result<AuthSession>> loginWithGoogle({required String idToken}) async {
    final result = await ref.read(loginWithGoogleUseCaseProvider)(
      idToken: idToken,
    );
    if (result case Success<AuthSession>(:final data)) {
      await _persistAndAuthenticate(data);
      ref.read(isGoogleAccountProvider.notifier).set(true);
    }
    return result;
  }

  Future<Result<AppUser>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    String? universityId,
  }) async {
    return ref.read(registerUseCaseProvider)(
      name: name,
      email: email,
      phone: phone,
      password: password,
      universityId: universityId,
    );
  }

  Future<Result<AuthSession>> verifyEmail({
    required String email,
    required String code,
  }) async {
    final result = await ref.read(verifyEmailUseCaseProvider)(
      email: email,
      code: code,
    );
    if (result case Success<AuthSession>(:final data)) {
      await _persistAndAuthenticate(data);
      ref.read(isGoogleAccountProvider.notifier).set(false);
    }
    return result;
  }

  Future<Result<void>> logout() async {
    final result = await ref.read(logoutUseCaseProvider)();
    await ref.read(authStatusProvider).setGuest();
    ref.read(isGoogleAccountProvider.notifier).set(false);
    state = const AuthState.guest();
    return result;
  }

  void updateUser(AppUser user) {
    state = AuthState.authenticated(user);
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

/// Listenable يستمع لـ authControllerProvider لتحديث GoRouter تلقائياً عبر refreshListenable
class AuthControllerListenable extends ChangeNotifier {
  AuthControllerListenable(Ref ref) {
    ref.listen<AuthState>(authControllerProvider, (_, _) => notifyListeners());
    ref.watch(authStatusProvider).addListener(notifyListeners);
  }
}

final authRouterListenableProvider = Provider<AuthControllerListenable>((ref) {
  final listenable = AuthControllerListenable(ref);
  ref.onDispose(listenable.dispose);
  return listenable;
});

class _IsGoogleAccountNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final isGoogleAccountProvider =
    NotifierProvider<_IsGoogleAccountNotifier, bool>(
      _IsGoogleAccountNotifier.new,
    );
