// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReviewModel _$ReviewModelFromJson(Map<String, dynamic> json) => _ReviewModel(
  id: (json['id'] as num).toInt(),
  rating: (json['rating'] as num).toInt(),
  title: json['title'] as String? ?? '',
  comment: json['comment'] as String? ?? '',
  images:
      (json['images'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  authorName: json['author_name'] as String? ?? 'Client',
  verifiedPurchase: json['verified_purchase'] as bool? ?? false,
  isMine: json['is_mine'] as bool? ?? false,
  createdAt: DateTime.parse(json['created_at'] as String),
  status: json['status'] as String?,
  rejectionReason: json['rejection_reason'] as String? ?? '',
);

Map<String, dynamic> _$ReviewModelToJson(_ReviewModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'rating': instance.rating,
      'title': instance.title,
      'comment': instance.comment,
      'images': instance.images,
      'author_name': instance.authorName,
      'verified_purchase': instance.verifiedPurchase,
      'is_mine': instance.isMine,
      'created_at': instance.createdAt.toIso8601String(),
      'status': instance.status,
      'rejection_reason': instance.rejectionReason,
    };
