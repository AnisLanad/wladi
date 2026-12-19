import 'package:freezed_annotation/freezed_annotation.dart';

part 'catalog_entities.freezed.dart';

/// Catégorie (arbre à 2 niveaux : racine → sous-catégories).
@freezed
abstract class Category with _$Category {
  const factory Category({
    required int id,
    required String name,
    required String slug,
    String? imageUrl,
    Category? parent,
    @Default(<Category>[]) List<Category> children,
  }) = _Category;
}

@freezed
abstract class Brand with _$Brand {
  const factory Brand({
    required int id,
    required String name,
    required String slug,
    String? logoUrl,
  }) = _Brand;
}

/// Statut de stock dérivé côté serveur.
enum StockStatus {
  inStock,
  outOfStock,
  backorder;

  static StockStatus fromApi(String? value) => switch (value) {
    'out_of_stock' => StockStatus.outOfStock,
    'backorder' => StockStatus.backorder,
    _ => StockStatus.inStock,
  };
}

/// Produit tel qu'affiché dans les listes (`ProductCard`).
@freezed
abstract class Product with _$Product {
  const factory Product({
    required String id,
    required String slug,
    required String name,
    Category? category,
    Brand? brand,
    required double price,
    double? compareAtPrice,
    @Default(0) int discountPercent,
    String? imageUrl,
    String? thumbnailUrl,
    @Default(0) double ratingAvg,
    @Default(0) int ratingCount,
    @Default(0) int soldCount,
    @Default(StockStatus.inStock) StockStatus stockStatus,
    @Default(false) bool isFavorite,
  }) = _Product;

  const Product._();

  bool get hasDiscount =>
      compareAtPrice != null && compareAtPrice! > price && discountPercent > 0;

  bool get isOutOfStock => stockStatus == StockStatus.outOfStock;
}

@freezed
abstract class ProductImage with _$ProductImage {
  const factory ProductImage({required String url, String? thumbnailUrl}) =
      _ProductImage;
}

/// Caractéristique libre (Écran, Processeur, RAM...).
@freezed
abstract class ProductAttribute with _$ProductAttribute {
  const factory ProductAttribute({
    required String name,
    required String value,
  }) = _ProductAttribute;
}

/// Couleur du référentiel (`{name, hex}`), hex au format `#RRGGBB`.
@freezed
abstract class ColorOption with _$ColorOption {
  const factory ColorOption({required String name, required String hex}) =
      _ColorOption;
}

@freezed
abstract class ProductVariant with _$ProductVariant {
  const factory ProductVariant({
    required int id,
    String? size,
    String? color,
    @Default('') String sku,
    required double effectivePrice,
    @Default(0) int stock,
  }) = _ProductVariant;
}

/// Détail produit : la partie « carte » + médias, attributs et variantes.
@freezed
abstract class ProductDetail with _$ProductDetail {
  const factory ProductDetail({
    required Product summary,
    @Default('') String description,
    @Default('') String sku,
    @Default(0) int stock,
    @Default(false) bool allowBackorder,
    int? backorderLeadTime,
    String? videoUrl,
    @Default('') String fit,
    @Default('') String season,
    @Default(<ProductImage>[]) List<ProductImage> images,
    @Default(<ProductAttribute>[]) List<ProductAttribute> attributes,
    @Default(<ProductVariant>[]) List<ProductVariant> variants,
    @Default(<String>[]) List<String> sizes,
    @Default(<ColorOption>[]) List<ColorOption> colors,
    @Default(<Product>[]) List<Product> similar,
  }) = _ProductDetail;

  const ProductDetail._();

  bool get hasSizes => sizes.isNotEmpty;
  bool get hasColors => colors.isNotEmpty;

  /// Variante correspondant exactement à la sélection, si elle est complète.
  ProductVariant? findVariant({String? size, String? color}) {
    if (variants.isEmpty) return null;
    if (hasSizes && size == null) return null;
    if (hasColors && color == null) return null;
    for (final v in variants) {
      if ((!hasSizes || v.size == size) && (!hasColors || v.color == color)) {
        return v;
      }
    }
    return null;
  }

  /// Une option est proposable s'il existe une variante en stock compatible
  /// avec l'autre option déjà choisie (ou si la précommande est autorisée).
  bool isSizeAvailable(String size, {String? color}) =>
      _anyVariant((v) => v.size == size && (color == null || v.color == color));

  bool isColorAvailable(String color, {String? size}) =>
      _anyVariant((v) => v.color == color && (size == null || v.size == size));

  bool _anyVariant(bool Function(ProductVariant) test) {
    if (variants.isEmpty || allowBackorder) return true;
    return variants.any((v) => test(v) && v.stock > 0);
  }

  /// Prix affiché pour la sélection (prix de la variante, sinon du produit).
  double priceFor({String? size, String? color}) =>
      findVariant(size: size, color: color)?.effectivePrice ?? summary.price;

  /// Stock disponible pour la sélection (stock produit si incomplète).
  int stockFor({String? size, String? color}) {
    final variant = findVariant(size: size, color: color);
    return variant?.stock ?? stock;
  }

  /// La sélection doit être complète avant l'ajout au panier.
  bool isSelectionComplete({String? size, String? color}) =>
      (!hasSizes || size != null) && (!hasColors || color != null);

  /// Commandable : en stock, ou précommande autorisée.
  bool canOrder({String? size, String? color}) {
    if (allowBackorder) return true;
    if (summary.isOutOfStock) return false;
    return stockFor(size: size, color: color) > 0;
  }
}

@freezed
abstract class HomeTab with _$HomeTab {
  const factory HomeTab({required String slug, required String name}) =
      _HomeTab;
}

/// Bannière du carrousel d'accueil. [link] : `product:<slug>`,
/// `category:<slug>`, URL ou vide.
@freezed
abstract class HomeBanner with _$HomeBanner {
  const factory HomeBanner({
    required int id,
    @Default('') String title,
    @Default('') String subtitle,
    String? imageUrl,
    @Default('') String link,
  }) = _HomeBanner;
}

/// Bandeau texte promotionnel (« Back to school discount, up to 50% off »).
@freezed
abstract class PromoStrip with _$PromoStrip {
  const factory PromoStrip({required String text, @Default('') String link}) =
      _PromoStrip;
}

@freezed
abstract class HomeFeed with _$HomeFeed {
  const factory HomeFeed({
    @Default(<HomeTab>[]) List<HomeTab> tabs,
    @Default(<HomeBanner>[]) List<HomeBanner> banners,
    PromoStrip? promoStrip,
    @Default(<Category>[]) List<Category> categories,
    @Default(<Product>[]) List<Product> newProducts,
    @Default(<Product>[]) List<Product> dailyDeals,
    @Default(<Product>[]) List<Product> bestSellers,

    /// « Pour vos enfants » (Module 14) : sélection d'après les enfants et
    /// centres d'intérêt du parent connecté ; vide pour un invité.
    @Default(<Product>[]) List<Product> forYou,
  }) = _HomeFeed;
}

/// Arbre des catégories + bandeau promo de l'écran Catégories.
@freezed
abstract class CategoryCatalog with _$CategoryCatalog {
  const factory CategoryCatalog({
    @Default(<Category>[]) List<Category> roots,
    PromoStrip? promoStrip,
  }) = _CategoryCatalog;
}

/// Facettes disponibles pour le tiroir Filtres.
@freezed
abstract class ProductFacets with _$ProductFacets {
  const factory ProductFacets({
    @Default(<Brand>[]) List<Brand> brands,
    @Default(<String>[]) List<String> sizes,
    @Default(<ColorOption>[]) List<ColorOption> colors,
    @Default(<String>[]) List<String> fits,
    @Default(<String>[]) List<String> seasons,

    /// Tranches d'âge présentes (codes de l'API, dans l'ordre 0-2 → 14-18).
    @Default(<String>[]) List<String> ageRanges,
    @Default(0) double minPrice,
    @Default(0) double maxPrice,
  }) = _ProductFacets;
}

@freezed
abstract class SearchSuggestions with _$SearchSuggestions {
  const factory SearchSuggestions({
    @Default(<Product>[]) List<Product> products,
    @Default(<Category>[]) List<Category> categories,
  }) = _SearchSuggestions;

  const SearchSuggestions._();

  bool get isEmpty => products.isEmpty && categories.isEmpty;
}

/// Page d'une liste paginée (`{ data, meta: { page, limit, total } }`).
class PageResult<T> {
  const PageResult({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
  });

  final List<T> items;
  final int page;
  final int limit;
  final int total;

  bool get hasMore => page * limit < total;
}
