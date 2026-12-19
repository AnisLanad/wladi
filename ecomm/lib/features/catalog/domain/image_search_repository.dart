import 'image_search.dart';

/// Recherche par image (Module 16). Toutes les méthodes lèvent une `Failure`.
abstract interface class ImageSearchRepository {
  Future<ImageSearchConfig> getConfig();

  /// Produits ressemblant à la photo [bytes] (JPEG / PNG / WebP).
  Future<ImageSearchResult> search(List<int> bytes, {required String filename});
}
