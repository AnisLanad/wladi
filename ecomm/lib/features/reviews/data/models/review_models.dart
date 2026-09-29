// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/utils/formatters.dart';
import '../../domain/review_entities.dart';

part 'review_models.freezed.dart';
part 'review_models.g.dart';

/// Avis renvoyé par l'API (liste publique ou avis du client).
@freezed
abstract class ReviewModel with _$ReviewModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ReviewModel({
    required int id,
    required int rating,
    @Default('') String title,
    @Default('') String comment,
    @Default([]) List<String> images,
    @Default('Client') String authorName,
    @Default(false) bool verifiedPurchase,
    @Default(false) bool isMine,
    required DateTime createdAt,
    String? status,
    @Default('') String rejectionReason,
  }) = _ReviewModel;

  const ReviewModel._();

  factory ReviewModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewModelFromJson(json);

  Review toEntity() => Review(
    id: id,
    rating: rating,
    title: title,
    comment: comment,
    images: images,
    authorName: authorName,
    verifiedPurchase: verifiedPurchase,
    isMine: isMine,
    createdAt: createdAt,
    status: ReviewStatus.fromApi(status),
    rejectionReason: rejectionReason,
  );
}

/// `meta.summary` : `{ average, count, distribution: {"1": n, ..., "5": n} }`.
RatingSummary ratingSummaryFromJson(Map<String, dynamic>? json) {
  if (json == null) return const RatingSummary();
  final raw = json['distribution'] as Map<String, dynamic>? ?? const {};
  return RatingSummary(
    average: Formatters.parseAmount(json['average']),
    count: (json['count'] as num?)?.toInt() ?? 0,
    distribution: {
      for (final MapEntry(:key, :value) in raw.entries)
        if (int.tryParse(key) != null) int.parse(key): (value as num).toInt(),
    },
  );
}

/// `{ data: [...], meta: { page, limit, total, summary, mine, can_review } }`.
ReviewPage reviewPageFromJson(Map<String, dynamic> json) {
  final meta = json['meta'] as Map<String, dynamic>? ?? const {};
  final mine = meta['mine'];
  return ReviewPage(
    items: [
      for (final row in json['data'] as List? ?? const [])
        ReviewModel.fromJson(row as Map<String, dynamic>).toEntity(),
    ],
    page: (meta['page'] as num?)?.toInt() ?? 1,
    total: (meta['total'] as num?)?.toInt() ?? 0,
    summary: ratingSummaryFromJson(meta['summary'] as Map<String, dynamic>?),
    mine: mine is Map<String, dynamic>
        ? ReviewModel.fromJson(mine).toEntity()
        : null,
    canReview: meta['can_review'] as bool? ?? false,
  );
}
