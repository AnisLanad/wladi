import 'package:flutter/foundation.dart' hide Category;
import 'package:freezed_annotation/freezed_annotation.dart';

import 'catalog_entities.dart';

part 'image_search.freezed.dart';

/// Recherches par image restantes aujourd'hui pour le client connecté.
@freezed
abstract class ImageSearchQuota with _$ImageSearchQuota {
  const factory ImageSearchQuota({
    required int limit,
    required int used,
    required int remaining,
  }) = _ImageSearchQuota;
}

/// `GET /api/search/image/config` : l'icône appareil photo n'est affichée que
/// si la fonction est activée (et le catalogue indexé) côté serveur.
@freezed
abstract class ImageSearchConfig with _$ImageSearchConfig {
  const factory ImageSearchConfig({
    @Default(false) bool enabled,
    @Default(8) int maxUploadMb,
    ImageSearchQuota? quota,
  }) = _ImageSearchConfig;
}

/// Qualité des résultats : articles ressemblants, ou à défaut les plus
/// proches du catalogue (annoncés comme tels), ou rien.
enum ImageSearchMatch {
  similar,
  approximate,
  none;

  static ImageSearchMatch fromApi(String? value) => switch (value) {
    'similar' => similar,
    'approximate' => approximate,
    _ => none,
  };
}

/// Résultat de `POST /api/search/image`.
@freezed
abstract class ImageSearchResult with _$ImageSearchResult {
  const factory ImageSearchResult({
    @Default(<Product>[]) List<Product> products,
    @Default(ImageSearchMatch.none) ImageSearchMatch match,

    /// Catégorie de l'article le plus ressemblant (lien « Voir plus dans… »).
    Category? category,
    ImageSearchQuota? quota,
  }) = _ImageSearchResult;

  const ImageSearchResult._();

  bool get isEmpty => products.isEmpty;
}
