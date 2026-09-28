import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

enum UserRole { customer, admin }

/// Utilisateur connecté.
@freezed
abstract class User with _$User {
  const factory User({
    required String id,
    required String email,
    String? phone,
    @Default('') String firstName,
    @Default('') String lastName,
    String? avatarUrl,
    @Default(false) bool isVerified,
    @Default(UserRole.customer) UserRole role,
  }) = _User;

  const User._();

  String get fullName => '$firstName $lastName'.trim();
}
