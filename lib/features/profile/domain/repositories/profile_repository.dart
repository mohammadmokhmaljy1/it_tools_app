import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/auth/domain/entities/auth_entities.dart';

abstract class ProfileRepository {
  Future<Result<AppUser>> updateMe({
    required String name,
    required String phone,
    University? university,
  });

  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<Result<void>> deleteAccount();
}
