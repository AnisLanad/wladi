// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WilayaModel _$WilayaModelFromJson(Map<String, dynamic> json) => _WilayaModel(
  code: (json['code'] as num).toInt(),
  name: json['name'] as String,
  nameAr: json['name_ar'] as String? ?? '',
  isDelivered: json['is_delivered'] as bool? ?? true,
);

Map<String, dynamic> _$WilayaModelToJson(_WilayaModel instance) =>
    <String, dynamic>{
      'code': instance.code,
      'name': instance.name,
      'name_ar': instance.nameAr,
      'is_delivered': instance.isDelivered,
    };

_CommuneModel _$CommuneModelFromJson(Map<String, dynamic> json) =>
    _CommuneModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      nameAr: json['name_ar'] as String? ?? '',
    );

Map<String, dynamic> _$CommuneModelToJson(_CommuneModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'name_ar': instance.nameAr,
    };

_AddressModel _$AddressModelFromJson(Map<String, dynamic> json) =>
    _AddressModel(
      id: json['id'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      phone: json['phone'] as String,
      wilaya: WilayaModel.fromJson(json['wilaya'] as Map<String, dynamic>),
      commune: CommuneModel.fromJson(json['commune'] as Map<String, dynamic>),
      postcode: json['postcode'] as String,
      street: json['street'] as String,
      isDefault: json['is_default'] as bool? ?? false,
      isDeliverable: json['is_deliverable'] as bool? ?? true,
    );

Map<String, dynamic> _$AddressModelToJson(_AddressModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'first_name': instance.firstName,
      'last_name': instance.lastName,
      'phone': instance.phone,
      'wilaya': instance.wilaya,
      'commune': instance.commune,
      'postcode': instance.postcode,
      'street': instance.street,
      'is_default': instance.isDefault,
      'is_deliverable': instance.isDeliverable,
    };

_ShippingOptionModel _$ShippingOptionModelFromJson(Map<String, dynamic> json) =>
    _ShippingOptionModel(
      mode: json['mode'] as String,
      fee: _money(json['fee']),
      baseFee: _money(json['base_fee']),
      isFree: json['is_free'] as bool? ?? false,
      deliveryDays: json['delivery_days'] as String? ?? '',
    );

Map<String, dynamic> _$ShippingOptionModelToJson(
  _ShippingOptionModel instance,
) => <String, dynamic>{
  'mode': instance.mode,
  'fee': instance.fee,
  'base_fee': instance.baseFee,
  'is_free': instance.isFree,
  'delivery_days': instance.deliveryDays,
};

_ShippingQuoteModel _$ShippingQuoteModelFromJson(Map<String, dynamic> json) =>
    _ShippingQuoteModel(
      wilaya: WilayaModel.fromJson(json['wilaya'] as Map<String, dynamic>),
      options:
          (json['options'] as List<dynamic>?)
              ?.map(
                (e) => ShippingOptionModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <ShippingOptionModel>[],
      freeDeliveryFrom: _moneyOrNull(json['free_delivery_from']),
      currency: json['currency'] as String? ?? 'DZD',
    );

Map<String, dynamic> _$ShippingQuoteModelToJson(_ShippingQuoteModel instance) =>
    <String, dynamic>{
      'wilaya': instance.wilaya,
      'options': instance.options,
      'free_delivery_from': instance.freeDeliveryFrom,
      'currency': instance.currency,
    };

_ShippingInfoModel _$ShippingInfoModelFromJson(Map<String, dynamic> json) =>
    _ShippingInfoModel(
      home: ShippingOptionModel.fromJson(json['home'] as Map<String, dynamic>),
      stopdesk: ShippingOptionModel.fromJson(
        json['stopdesk'] as Map<String, dynamic>,
      ),
      freeDeliveryFrom: _moneyOrNull(json['free_delivery_from']),
      carrier: json['carrier'] as String? ?? 'Yalidine',
    );

Map<String, dynamic> _$ShippingInfoModelToJson(_ShippingInfoModel instance) =>
    <String, dynamic>{
      'home': instance.home,
      'stopdesk': instance.stopdesk,
      'free_delivery_from': instance.freeDeliveryFrom,
      'carrier': instance.carrier,
    };

_StopdeskModel _$StopdeskModelFromJson(Map<String, dynamic> json) =>
    _StopdeskModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      address: json['address'] as String? ?? '',
      commune: json['commune'] as String? ?? '',
    );

Map<String, dynamic> _$StopdeskModelToJson(_StopdeskModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'address': instance.address,
      'commune': instance.commune,
    };
