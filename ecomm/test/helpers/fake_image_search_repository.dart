import 'package:ecomm/features/catalog/domain/image_search.dart';
import 'package:ecomm/features/catalog/domain/image_search_repository.dart';

/// Recherche par image en mémoire (aucun appel réseau) : réglages et
/// résultat configurables, appels enregistrés.
class FakeImageSearchRepository implements ImageSearchRepository {
  FakeImageSearchRepository({
    this.config = const ImageSearchConfig(enabled: true),
    this.result = const ImageSearchResult(),
    this.error,
  });

  ImageSearchConfig config;
  ImageSearchResult result;

  /// Levée par [search] si non nulle.
  Object? error;

  final searches = <({int length, String filename})>[];
  var configCalls = 0;

  @override
  Future<ImageSearchConfig> getConfig() async {
    configCalls++;
    return config;
  }

  @override
  Future<ImageSearchResult> search(
    List<int> bytes, {
    required String filename,
  }) async {
    searches.add((length: bytes.length, filename: filename));
    if (error case final Object failure) throw failure;
    return result;
  }
}
