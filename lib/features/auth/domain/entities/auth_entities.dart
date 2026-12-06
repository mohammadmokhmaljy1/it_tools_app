import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_entities.freezed.dart';

@freezed
abstract class University with _$University {
  const factory University({required String id, required String name}) =
      _University;
}

@freezed
abstract class AppUser with _$AppUser {
  const factory AppUser({
    required String id,
    required String name,
    required String email,
    required String phone,
    University? university,
    @Default(false) bool emailVerified,
    @Default(false) bool pickupOnly,
  }) = _AppUser;
}

@freezed
abstract class AuthTokens with _$AuthTokens {
  const factory AuthTokens({
    required String accessToken,
    required String refreshToken,
  }) = _AuthTokens;
}
