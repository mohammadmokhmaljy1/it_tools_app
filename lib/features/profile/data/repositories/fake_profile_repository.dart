import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:it_tools_app/core/errors/failure.dart';
import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/auth/domain/entities/auth_entities.dart';
import 'package:it_tools_app/features/auth/presentation/providers/auth_controller.dart';
import 'package:it_tools_app/features/profile/domain/repositories/profile_repository.dart';

class FakeProfileRepository implements ProfileRepository {
  final Ref _ref;

  FakeProfileRepository(this._ref);

  @override
  Future<Result<AppUser>> updateMe({
    required String name,
    required String phone,
    University? university,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final current = _ref.read(authControllerProvider).currentUser;
    if (current == null) {
      return const Error(
        UnauthorizedFailure(message: 'يرجى تسجيل الدخول أولاً'),
      );
    }

    final updated = current.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      university: university,
    );
    return Success(updated);
  }

  @override
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (currentPassword.trim().isEmpty) {
      return const Error(
        ValidationFailure(message: 'يرجى إدخال كلمة المرور الحالية'),
      );
    }
    if (newPassword.trim().length < 6) {
      return const Error(
        ValidationFailure(message: 'كلمة المرور الجديدة قصيرة جداً'),
      );
    }
    return const Success(null);
  }

  @override
  Future<Result<void>> deleteAccount() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return const Success(null);
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return FakeProfileRepository(ref);
});
