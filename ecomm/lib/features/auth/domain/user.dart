import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

enum UserRole { customer, admin }

/// Genre facultatif du profil (`male` / `female` côté API).
enum Gender {
  male('Homme'),
  female('Femme');

  const Gender(this.label);

  final String label;

  static Gender? fromApi(String? value) =>
      Gender.values.where((g) => g.name == value).firstOrNull;
}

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
    DateTime? birthDate,
    Gender? gender,
    @Default(false) bool isVerified,

    /// Faux pour un compte créé avec Google sans mot de passe défini.
    @Default(true) bool hasPassword,
    @Default(UserRole.customer) UserRole role,
  }) = _User;

  const User._();

  String get fullName => '$firstName $lastName'.trim();
}
