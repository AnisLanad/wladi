import 'package:freezed_annotation/freezed_annotation.dart';

part 'address_entities.freezed.dart';

/// Wilaya du référentiel (58) ; [isDelivered] faux si exclue par l'admin.
@freezed
abstract class Wilaya with _$Wilaya {
  const factory Wilaya({
    required int code,
    required String name,
    @Default('') String nameAr,
    @Default(true) bool isDelivered,
  }) = _Wilaya;

  const Wilaya._();

  /// « 16 - Alger » (listes de sélection).
  String get label => '${code.toString().padLeft(2, '0')} - $name';
}

/// Commune (« District » du formulaire Figma 28).
@freezed
abstract class Commune with _$Commune {
  const factory Commune({
    required int id,
    required String name,
    @Default('') String nameAr,
  }) = _Commune;
}

/// Adresse de livraison enregistrée dans le compte.
@freezed
abstract class Address with _$Address {
  const factory Address({
    required String id,
    required String firstName,
    required String lastName,

    /// Format international « +213XXXXXXXXX ».
    required String phone,
    required Wilaya wilaya,
    required Commune commune,
    required String postcode,
    required String street,
    @Default(false) bool isDefault,

    /// Faux si la wilaya a été exclue de la livraison depuis l'enregistrement.
    @Default(true) bool isDeliverable,
  }) = _Address;

  const Address._();

  String get fullName => '$firstName $lastName'.trim();

  /// « 12 rue X, Bab Ezzouar 16000, Alger ».
  String get oneLine => '$street, ${commune.name} $postcode, ${wilaya.name}';

  /// « 0550 12 34 56 » (affichage local).
  String get displayPhone {
    final local = phone.startsWith('+213') ? '0${phone.substring(4)}' : phone;
    if (local.length != 10) return local;
    return '${local.substring(0, 4)} ${local.substring(4, 6)} '
        '${local.substring(6, 8)} ${local.substring(8)}';
  }
}

/// Saisie du formulaire d'adresse (création / modification).
@freezed
abstract class AddressDraft with _$AddressDraft {
  const factory AddressDraft({
    required String firstName,
    required String lastName,
    required String phone,
    required int wilayaCode,
    required int communeId,
    required String postcode,
    required String street,
    @Default(false) bool isDefault,
  }) = _AddressDraft;

  const AddressDraft._();

  Map<String, dynamic> toJson() => {
    'first_name': firstName.trim(),
    'last_name': lastName.trim(),
    'phone': phone.trim(),
    'wilaya': wilayaCode,
    'commune': communeId,
    'postcode': postcode.trim(),
    'street': street.trim(),
    'is_default': isDefault,
  };
}
