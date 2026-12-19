import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/catalog_entities.dart';
import '../domain/image_search.dart';
import '../domain/image_search_repository.dart';
import 'models/catalog_models.dart';

/// Appels de la recherche par image ; les produits et la catégorie suivent
/// les formats du catalogue (`ProductCardModel`, `CategoryModel`).
class ImageSearchRepositoryImpl implements ImageSearchRepository {
  const ImageSearchRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<ImageSearchConfig> getConfig() async {
    final json = await _api.get<Map<String, dynamic>>(
      ApiEndpoints.imageSearchConfig,
    );
    return ImageSearchConfig(
      enabled: json['enabled'] == true,
      maxUploadMb: (json['max_upload_mb'] as num?)?.toInt() ?? 8,
      quota: parseImageSearchQuota(json['quota']),
    );
  }

  @override
  Future<ImageSearchResult> search(
    List<int> bytes, {
    required String filename,
  }) async {
    final json = await _api.multipart<Map<String, dynamic>>(
      ApiEndpoints.imageSearch,
      files: {
        'image': [UploadFile(bytes: bytes, filename: filename)],
      },
    );
    return parseImageSearchResult(json);
  }
}

ImageSearchQuota? parseImageSearchQuota(Object? raw) {
  if (raw is! Map) return null;
  int read(String key) => (raw[key] as num?)?.toInt() ?? 0;
  return ImageSearchQuota(
    limit: read('limit'),
    used: read('used'),
    remaining: read('remaining'),
  );
}

ImageSearchResult parseImageSearchResult(Map<String, dynamic> json) {
  final meta = json['meta'] is Map
      ? Map<String, dynamic>.from(json['meta'] as Map)
      : const <String, dynamic>{};
  final data = json['data'] is List ? json['data'] as List : const [];
  final category = meta['category'];
  final products = <Product>[
    for (final item in data)
      if (item is Map)
        ProductCardModel.fromJson(Map<String, dynamic>.from(item)).toEntity(),
  ];
  return ImageSearchResult(
    products: products,
    match: products.isEmpty
        ? ImageSearchMatch.none
        : ImageSearchMatch.fromApi(meta['match'] as String?),
    category: category is Map
        ? CategoryModel.fromJson(Map<String, dynamic>.from(category)).toEntity()
        : null,
    quota: parseImageSearchQuota(meta['quota']),
  );
}

final imageSearchRepositoryProvider = Provider<ImageSearchRepository>(
  (ref) => ImageSearchRepositoryImpl(ref.watch(apiClientProvider)),
);
