// Les annotations `@JsonKey` sur les paramètres d'une factory freezed sont
// correctes (reportées sur les champs générés).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/utils/formatters.dart';
import '../../domain/address_entities.dart';
import '../../domain/shipping_entities.dart';

part 'address_models.freezed.dart';
part 'address_models.g.dart';

// Montants : chaînes « 600.00 » côté API.
double _money(Object? value) => Formatters.parseAmount(value);
double? _moneyOrNull(Object? value) =>
    value == null ? null : Formatters.parseAmount(value);

/// `GET /api/geo/wilayas` (et wilaya imbriquée d'une adresse).
@freezed
abstract class WilayaModel with _$WilayaModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory WilayaModel({
    required int code,
    required String name,
    @Default('') String nameAr,
    @Default(true) bool isDelivered,
  }) = _WilayaModel;

  const WilayaModel._();

  factory WilayaModel.fromJson(Map<String, dynamic> json) =>
      _$WilayaModelFromJson(json);

  Wilaya toEntity() =>
      Wilaya(code: code, name: name, nameAr: nameAr, isDelivered: isDelivered);
}

@freezed
abstract class CommuneModel with _$CommuneModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory CommuneModel({
    required int id,
    required String name,
    @Default('') String nameAr,
  }) = _CommuneModel;

  const CommuneModel._();

  factory CommuneModel.fromJson(Map<String, dynamic> json) =>
      _$CommuneModelFromJson(json);

  Commune toEntity() => Commune(id: id, name: name, nameAr: nameAr);
}

/// `GET /api/addresses` (une ligne).
@freezed
abstract class AddressModel with _$AddressModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory AddressModel({
    required String id,
    required String firstName,
    required String lastName,
    required String phone,
    required WilayaModel wilaya,
    required CommuneModel commune,
    required String postcode,
    required String street,
    @Default(false) bool isDefault,
    @Default(true) bool isDeliverable,
  }) = _AddressModel;

  const AddressModel._();

  factory AddressModel.fromJson(Map<String, dynamic> json) =>
      _$AddressModelFromJson(json);

  Address toEntity() => Address(
    id: id,
    firstName: firstName,
    lastName: lastName,
    phone: phone,
    wilaya: wilaya.toEntity().copyWith(isDelivered: isDeliverable),
    commune: commune.toEntity(),
    postcode: postcode,
    street: street,
    isDefault: isDefault,
    isDeliverable: isDeliverable,
  );
}

@freezed
abstract class ShippingOptionModel with _$ShippingOptionModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ShippingOptionModel({
    required String mode,
    @JsonKey(fromJson: _money) required double fee,
    @JsonKey(fromJson: _money) required double baseFee,
    @Default(false) bool isFree,
    @Default('') String deliveryDays,
  }) = _ShippingOptionModel;

  const ShippingOptionModel._();

  factory ShippingOptionModel.fromJson(Map<String, dynamic> json) =>
      _$ShippingOptionModelFromJson(json);

  ShippingOption toEntity() => ShippingOption(
    mode: DeliveryMode.fromApi(mode),
    fee: fee,
    baseFee: baseFee,
    isFree: isFree,
    deliveryDays: deliveryDays,
  );
}

/// `GET /api/shipping/quote?wilaya=` (sans `mode` : les deux options).
@freezed
abstract class ShippingQuoteModel with _$ShippingQuoteModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ShippingQuoteModel({
    required WilayaModel wilaya,
    @Default(<ShippingOptionModel>[]) List<ShippingOptionModel> options,
    @JsonKey(fromJson: _moneyOrNull) double? freeDeliveryFrom,
    @Default('DZD') String currency,
  }) = _ShippingQuoteModel;

  const ShippingQuoteModel._();

  factory ShippingQuoteModel.fromJson(Map<String, dynamic> json) =>
      _$ShippingQuoteModelFromJson(json);

  ShippingQuote toEntity() => ShippingQuote(
    wilayaCode: wilaya.code,
    options: [for (final option in options) option.toEntity()],
    freeDeliveryFrom: freeDeliveryFrom,
    currency: currency,
  );
}

/// `GET /api/shipping/info`
@freezed
abstract class ShippingInfoModel with _$ShippingInfoModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ShippingInfoModel({
    required ShippingOptionModel home,
    required ShippingOptionModel stopdesk,
    @JsonKey(fromJson: _moneyOrNull) double? freeDeliveryFrom,
    @Default('Yalidine') String carrier,
  }) = _ShippingInfoModel;

  const ShippingInfoModel._();

  factory ShippingInfoModel.fromJson(Map<String, dynamic> json) =>
      _$ShippingInfoModelFromJson(json);

  ShippingInfo toEntity() => ShippingInfo(
    home: home.toEntity(),
    stopdesk: stopdesk.toEntity(),
    freeDeliveryFrom: freeDeliveryFrom,
    carrier: carrier,
  );
}

@freezed
abstract class StopdeskModel with _$StopdeskModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory StopdeskModel({
    required int id,
    required String name,
    @Default('') String address,
    @Default('') String commune,
  }) = _StopdeskModel;

  const StopdeskModel._();

  factory StopdeskModel.fromJson(Map<String, dynamic> json) =>
      _$StopdeskModelFromJson(json);

  Stopdesk toEntity() =>
      Stopdesk(id: id, name: name, address: address, commune: commune);
}
