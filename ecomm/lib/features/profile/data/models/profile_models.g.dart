// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserPreferencesModel _$UserPreferencesModelFromJson(
  Map<String, dynamic> json,
) => _UserPreferencesModel(
  language: json['language'] as String? ?? 'fr',
  notifyPush: json['notify_push'] as bool? ?? true,
  notifyEmail: json['notify_email'] as bool? ?? true,
  notifySms: json['notify_sms'] as bool? ?? false,
);

Map<String, dynamic> _$UserPreferencesModelToJson(
  _UserPreferencesModel instance,
) => <String, dynamic>{
  'language': instance.language,
  'notify_push': instance.notifyPush,
  'notify_email': instance.notifyEmail,
  'notify_sms': instance.notifySms,
};

_ProfileSummaryModel _$ProfileSummaryModelFromJson(Map<String, dynamic> json) =>
    _ProfileSummaryModel(
      orders: (json['orders'] as num?)?.toInt() ?? 0,
      cart: (json['cart'] as num?)?.toInt() ?? 0,
      favorites: (json['favorites'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$ProfileSummaryModelToJson(
  _ProfileSummaryModel instance,
) => <String, dynamic>{
  'orders': instance.orders,
  'cart': instance.cart,
  'favorites': instance.favorites,
};

_ContentPageModel _$ContentPageModelFromJson(Map<String, dynamic> json) =>
    _ContentPageModel(
      slug: json['slug'] as String,
      title: json['title'] as String,
      body: json['body'] as String? ?? '',
      updatedAt: json['updated_at'] as String?,
    );

Map<String, dynamic> _$ContentPageModelToJson(_ContentPageModel instance) =>
    <String, dynamic>{
      'slug': instance.slug,
      'title': instance.title,
      'body': instance.body,
      'updated_at': instance.updatedAt,
    };
