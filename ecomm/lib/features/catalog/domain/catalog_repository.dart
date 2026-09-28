import 'catalog_entities.dart';
import 'product_query.dart';

/// Contrat du catalogue. Toutes les méthodes lèvent une `Failure`.
///
/// Les lectures stables (accueil, catégories, marques, détail, facettes)
/// sont mises en cache mémoire ; [forceRefresh] l'ignore (pull-to-refresh).
abstract interface class CatalogRepository {
  Future<HomeFeed> getHome({String tab = 'all', bool forceRefresh = false});

  Future<CategoryCatalog> getCategories({bool forceRefresh = false});

  Future<List<Brand>> getBrands({bool forceRefresh = false});

  Future<PageResult<Product>> getProducts(
    ProductQuery query, {
    int page = 1,
    int limit = 20,
  });

  Future<ProductFacets> getFilters({String? category, String? q});

  Future<ProductDetail> getProduct(String slug, {bool forceRefresh = false});

  Future<SearchSuggestions> search(String q);
}
