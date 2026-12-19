import '../../../core/utils/media_url.dart';
import '../domain/tryon_entities.dart';

/// Conversions JSON → entités des endpoints `/api/tryon*` (petits objets
/// plats : pas de code généré, comme la feature `kids`).
abstract final class TryOnJson {
  static TryOnConfig config(Map<String, dynamic> json) => TryOnConfig(
    enabled: json['enabled'] == true,
    maxItems: (json['max_items'] as num?)?.toInt() ?? 4,
    mannequins: _list(json['mannequins']).map(mannequin).toList(),
    defaultMannequin: (json['default_mannequin'] as String?) ?? '6-9',
    quota: quota(json['quota']),
  );

  static TryOnMannequin mannequin(Map<String, dynamic> json) => TryOnMannequin(
    ageRange: json['age_range'] as String,
    label: (json['label'] as String?) ?? json['age_range'] as String,
    imageUrl: resolveMediaUrl(json['image_url'] as String?),
  );

  static TryOnQuota? quota(Object? json) {
    if (json is! Map) return null;
    final map = Map<String, dynamic>.from(json);
    return TryOnQuota(
      limit: (map['limit'] as num?)?.toInt() ?? 0,
      used: (map['used'] as num?)?.toInt() ?? 0,
      remaining: (map['remaining'] as num?)?.toInt() ?? 0,
      resetsAt: DateTime.tryParse((map['resets_at'] as String?) ?? ''),
    );
  }

  static TryOnResult result(Map<String, dynamic> json) {
    final error = json['error'];
    final errorMap = error is Map ? Map<String, dynamic>.from(error) : null;
    return TryOnResult(
      id: json['id'] as String,
      status: TryOnStatus.fromApi(json['status'] as String?),
      imageUrl: resolveMediaUrl(json['image_url'] as String?),
      mannequin: (json['mannequin'] as String?) ?? '',
      productIds: _list(
        json['items'],
      ).map((item) => item['product_id'] as String).toList(),
      errorCode: errorMap?['code'] as String?,
      errorMessage: errorMap?['message'] as String?,
      reported: json['reported'] == true,
      quota: quota(json['quota']),
    );
  }

  static List<Map<String, dynamic>> _list(Object? json) => json is List
      ? json.whereType<Map>().map(Map<String, dynamic>.from).toList()
      : const [];
}
