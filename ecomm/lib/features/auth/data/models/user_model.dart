import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/user.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

/// Représentation JSON de `UserSerializer` (API Django).
@freezed
abstract class UserModel with _$UserModel {
  // ignore: invalid_annotation_target
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory UserModel({
    required String id,
    required String email,
    String? phone,
    @Default('') String firstName,
    @Default('') String lastName,
    @Default('') String avatarUrl,
    String? birthDate,
    @Default('') String gender,
    @Default(false) bool isVerified,
    @Default(true) bool hasPassword,
    @Default('customer') String role,
  }) = _UserModel;

  const UserModel._();

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  User toEntity() => User(
    id: id,
    email: email,
    phone: phone,
    firstName: firstName,
    lastName: lastName,
    avatarUrl: avatarUrl.isEmpty ? null : avatarUrl,
    birthDate: birthDate == null ? null : DateTime.tryParse(birthDate!),
    gender: Gender.fromApi(gender),
    isVerified: isVerified,
    hasPassword: hasPassword,
    role: role == 'admin' ? UserRole.admin : UserRole.customer,
  );
}

/// Réponse de `login` / `verify-email` : `{ access, refresh, user }`.
@freezed
abstract class AuthSessionModel with _$AuthSessionModel {
  const factory AuthSessionModel({
    required String access,
    required String refresh,
    required UserModel user,
  }) = _AuthSessionModel;

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) =>
      _$AuthSessionModelFromJson(json);
}
