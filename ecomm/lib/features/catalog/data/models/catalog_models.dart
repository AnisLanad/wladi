// Les annotations `@JsonKey` sur les paramètres d'une factory freezed sont
// correctes (reportées sur les champs générés).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/media_url.dart';
import '../../domain/catalog_entities.dart';

part 'catalog_models.freezed.dart';
part 'catalog_models.g.dart';

// Montants : chaînes « 3500.00 » côté API.
double _money(Object? value) => Formatters.parseAmount(value);
double? _moneyOrNull(Object? value) =>
    value == null ? null : Formatters.parseAmount(value);

/// `CategoryRef` / nœud de l'arbre (`children` seulement pour les racines).
@freezed
abstract class CategoryModel with _$CategoryModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory CategoryModel({
    required int id,
    required String name,
    required String slug,
    String? image,
    CategoryModel? parent,
    @Default(<CategoryModel>[]) List<CategoryModel> children,
  }) = _CategoryModel;

  const CategoryModel._();

  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryModelFromJson(json);

  Category toEntity() => Category(
    id: id,
    name: name,
    slug: slug,
    imageUrl: resolveMediaUrl(image),
    parent: parent?.toEntity(),
    children: children.map((c) => c.toEntity()).toList(),
  );
}

@freezed
abstract class BrandModel with _$BrandModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory BrandModel({
    required int id,
    required String name,
    required String slug,
    String? logo,
  }) = _BrandModel;

  const BrandModel._();

  factory BrandModel.fromJson(Map<String, dynamic> json) =>
      _$BrandModelFromJson(json);

  Brand toEntity() =>
      Brand(id: id, name: name, slug: slug, logoUrl: resolveMediaUrl(logo));
}

@freezed
abstract class ColorModel with _$ColorModel {
  const factory ColorModel({required String name, @Default('') String hex}) =
      _ColorModel;

  const ColorModel._();

  factory ColorModel.fromJson(Map<String, dynamic> json) =>
      _$ColorModelFromJson(json);

  ColorOption toEntity() => ColorOption(name: name, hex: hex);
}

/// `ProductCard` de l'API.
@freezed
abstract class ProductCardModel with _$ProductCardModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ProductCardModel({
    required String id,
    required String slug,
    required String name,
    CategoryModel? category,
    BrandModel? brand,
    @JsonKey(fromJson: _money) required double price,
    @JsonKey(fromJson: _moneyOrNull) double? compareAtPrice,
    @Default(0) int discountPercent,
    String? image,
    String? thumbnail,
    @JsonKey(fromJson: _money) @Default(0) double ratingAvg,
    @Default(0) int ratingCount,
    @Default(0) int soldCount,
    @Default('in_stock') String stockStatus,
    @Default(false) bool isFavorite,
  }) = _ProductCardModel;

  const ProductCardModel._();

  factory ProductCardModel.fromJson(Map<String, dynamic> json) =>
      _$ProductCardModelFromJson(json);

  Product toEntity() => Product(
    id: id,
    slug: slug,
    name: name,
    category: category?.toEntity(),
    brand: brand?.toEntity(),
    price: price,
    compareAtPrice: compareAtPrice,
    discountPercent: discountPercent,
    imageUrl: resolveMediaUrl(image),
    thumbnailUrl: resolveMediaUrl(thumbnail) ?? resolveMediaUrl(image),
    ratingAvg: ratingAvg,
    ratingCount: ratingCount,
    soldCount: soldCount,
    stockStatus: StockStatus.fromApi(stockStatus),
    isFavorite: isFavorite,
  );
}

@freezed
abstract class ProductImageModel with _$ProductImageModel {
  const factory ProductImageModel({
    required String image,
    String? thumbnail,
    @Default(0) int position,
  }) = _ProductImageModel;

  factory ProductImageModel.fromJson(Map<String, dynamic> json) =>
      _$ProductImageModelFromJson(json);
}

@freezed
abstract class ProductAttributeModel with _$ProductAttributeModel {
  const factory ProductAttributeModel({
    required String name,
    @Default('') String value,
    @Default(0) int position,
  }) = _ProductAttributeModel;

  factory ProductAttributeModel.fromJson(Map<String, dynamic> json) =>
      _$ProductAttributeModelFromJson(json);
}

@freezed
abstract class ProductVariantModel with _$ProductVariantModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ProductVariantModel({
    required int id,
    @Default(<String, dynamic>{}) Map<String, dynamic> options,
    @Default('') String sku,
    @JsonKey(fromJson: _money) required double effectivePrice,
    @Default(0) int stock,
  }) = _ProductVariantModel;

  const ProductVariantModel._();

  factory ProductVariantModel.fromJson(Map<String, dynamic> json) =>
      _$ProductVariantModelFromJson(json);

  ProductVariant toEntity() => ProductVariant(
    id: id,
    size: options['size']?.toString(),
    color: options['color']?.toString(),
    sku: sku,
    effectivePrice: effectivePrice,
    stock: stock,
  );
}

/// `ProductDetail` = `ProductCard` + médias, attributs, variantes.
@freezed
abstract class ProductDetailModel with _$ProductDetailModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ProductDetailModel({
    required String id,
    required String slug,
    required String name,
    CategoryModel? category,
    BrandModel? brand,
    @JsonKey(fromJson: _money) required double price,
    @JsonKey(fromJson: _moneyOrNull) double? compareAtPrice,
    @Default(0) int discountPercent,
    String? image,
    String? thumbnail,
    @JsonKey(fromJson: _money) @Default(0) double ratingAvg,
    @Default(0) int ratingCount,
    @Default(0) int soldCount,
    @Default('in_stock') String stockStatus,
    @Default(false) bool isFavorite,
    @Default('') String description,
    @Default('') String sku,
    @Default(0) int stock,
    @Default(false) bool allowBackorder,
    int? backorderLeadTime,
    @Default('') String videoUrl,
    @Default('') String fit,
    @Default('') String season,
    @Default(<ProductImageModel>[]) List<ProductImageModel> images,
    @Default(<ProductAttributeModel>[]) List<ProductAttributeModel> attributes,
    @Default(<ProductVariantModel>[]) List<ProductVariantModel> variants,
    @Default(<String>[]) List<String> sizes,
    @Default(<ColorModel>[]) List<ColorModel> colors,
    @Default(<ProductCardModel>[]) List<ProductCardModel> similar,
  }) = _ProductDetailModel;

  const ProductDetailModel._();

  factory ProductDetailModel.fromJson(Map<String, dynamic> json) =>
      _$ProductDetailModelFromJson(json);

  ProductDetail toEntity() {
    final sortedImages = [...images]
      ..sort((a, b) => a.position.compareTo(b.position));
    final sortedAttributes = [...attributes]
      ..sort((a, b) => a.position.compareTo(b.position));
    final gallery = [
      for (final img in sortedImages)
        if (resolveMediaUrl(img.image) case final url?)
          ProductImage(
            url: url,
            thumbnailUrl: resolveMediaUrl(img.thumbnail) ?? url,
          ),
    ];
    final mainImage = resolveMediaUrl(image);

    return ProductDetail(
      summary: Product(
        id: id,
        slug: slug,
        name: name,
        category: category?.toEntity(),
        brand: brand?.toEntity(),
        price: price,
        compareAtPrice: compareAtPrice,
        discountPercent: discountPercent,
        imageUrl: mainImage,
        thumbnailUrl: resolveMediaUrl(thumbnail) ?? mainImage,
        ratingAvg: ratingAvg,
        ratingCount: ratingCount,
        soldCount: soldCount,
        stockStatus: StockStatus.fromApi(stockStatus),
        isFavorite: isFavorite,
      ),
      description: description,
      sku: sku,
      stock: stock,
      allowBackorder: allowBackorder,
      backorderLeadTime: backorderLeadTime,
      videoUrl: videoUrl.isEmpty ? null : videoUrl,
      fit: fit,
      season: season,
      images: gallery.isEmpty && mainImage != null
          ? [ProductImage(url: mainImage)]
          : gallery,
      attributes: [
        for (final a in sortedAttributes)
          ProductAttribute(name: a.name, value: a.value),
      ],
      variants: variants.map((v) => v.toEntity()).toList(),
      sizes: sizes,
      colors: colors.map((c) => c.toEntity()).toList(),
      similar: similar.map((p) => p.toEntity()).toList(),
    );
  }
}

@freezed
abstract class HomeTabModel with _$HomeTabModel {
  const factory HomeTabModel({required String slug, required String name}) =
      _HomeTabModel;

  factory HomeTabModel.fromJson(Map<String, dynamic> json) =>
      _$HomeTabModelFromJson(json);
}

@freezed
abstract class BannerModel with _$BannerModel {
  const factory BannerModel({
    required int id,
    @Default('') String title,
    @Default('') String subtitle,
    String? image,
    @Default('') String link,
    @Default(0) int position,
  }) = _BannerModel;

  const BannerModel._();

  factory BannerModel.fromJson(Map<String, dynamic> json) =>
      _$BannerModelFromJson(json);

  HomeBanner toEntity() => HomeBanner(
    id: id,
    title: title,
    subtitle: subtitle,
    imageUrl: resolveMediaUrl(image),
    link: link,
  );
}

@freezed
abstract class PromoStripModel with _$PromoStripModel {
  const factory PromoStripModel({
    @Default('') String text,
    @Default('') String link,
  }) = _PromoStripModel;

  const PromoStripModel._();

  factory PromoStripModel.fromJson(Map<String, dynamic> json) =>
      _$PromoStripModelFromJson(json);

  PromoStrip? toEntity() =>
      text.trim().isEmpty ? null : PromoStrip(text: text, link: link);
}

/// Réponse de `GET /api/home`.
@freezed
abstract class HomeFeedModel with _$HomeFeedModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HomeFeedModel({
    @Default(<HomeTabModel>[]) List<HomeTabModel> tabs,
    @Default(<BannerModel>[]) List<BannerModel> banners,
    PromoStripModel? promoStrip,
    @Default(<CategoryModel>[]) List<CategoryModel> categories,
    @Default(<ProductCardModel>[]) List<ProductCardModel> newProducts,
    @Default(<ProductCardModel>[]) List<ProductCardModel> dailyDeals,
    @Default(<ProductCardModel>[]) List<ProductCardModel> bestSellers,
    // `null` côté API pour un invité ou un profil vide.
    @JsonKey(defaultValue: <ProductCardModel>[]) List<ProductCardModel>? forYou,
  }) = _HomeFeedModel;

  const HomeFeedModel._();

  factory HomeFeedModel.fromJson(Map<String, dynamic> json) =>
      _$HomeFeedModelFromJson(json);

  HomeFeed toEntity() => HomeFeed(
    tabs: [for (final t in tabs) HomeTab(slug: t.slug, name: t.name)],
    banners: banners.map((b) => b.toEntity()).toList(),
    promoStrip: promoStrip?.toEntity(),
    categories: categories.map((c) => c.toEntity()).toList(),
    newProducts: newProducts.map((p) => p.toEntity()).toList(),
    dailyDeals: dailyDeals.map((p) => p.toEntity()).toList(),
    bestSellers: bestSellers.map((p) => p.toEntity()).toList(),
    forYou: (forYou ?? const []).map((p) => p.toEntity()).toList(),
  );
}

@freezed
abstract class PriceBoundsModel with _$PriceBoundsModel {
  const factory PriceBoundsModel({
    @JsonKey(fromJson: _money) @Default(0) double min,
    @JsonKey(fromJson: _money) @Default(0) double max,
  }) = _PriceBoundsModel;

  factory PriceBoundsModel.fromJson(Map<String, dynamic> json) =>
      _$PriceBoundsModelFromJson(json);
}

/// Réponse de `GET /api/products/filters`.
@freezed
abstract class ProductFacetsModel with _$ProductFacetsModel {
  const factory ProductFacetsModel({
    @Default(<BrandModel>[]) List<BrandModel> brands,
    @Default(<String>[]) List<String> sizes,
    @Default(<ColorModel>[]) List<ColorModel> colors,
    @Default(<String>[]) List<String> fits,
    @Default(<String>[]) List<String> seasons,
    @JsonKey(name: 'age_ranges') @Default(<String>[]) List<String> ageRanges,
    PriceBoundsModel? price,
  }) = _ProductFacetsModel;

  const ProductFacetsModel._();

  factory ProductFacetsModel.fromJson(Map<String, dynamic> json) =>
      _$ProductFacetsModelFromJson(json);

  ProductFacets toEntity() => ProductFacets(
    brands: brands.map((b) => b.toEntity()).toList(),
    sizes: sizes,
    colors: colors.map((c) => c.toEntity()).toList(),
    fits: fits,
    seasons: seasons,
    ageRanges: ageRanges,
    minPrice: price?.min ?? 0,
    maxPrice: price?.max ?? 0,
  );
}

/// Réponse de `GET /api/search`.
@freezed
abstract class SearchSuggestionsModel with _$SearchSuggestionsModel {
  const factory SearchSuggestionsModel({
    @Default(<ProductCardModel>[]) List<ProductCardModel> products,
    @Default(<CategoryModel>[]) List<CategoryModel> categories,
  }) = _SearchSuggestionsModel;

  const SearchSuggestionsModel._();

  factory SearchSuggestionsModel.fromJson(Map<String, dynamic> json) =>
      _$SearchSuggestionsModelFromJson(json);

  SearchSuggestions toEntity() => SearchSuggestions(
    products: products.map((p) => p.toEntity()).toList(),
    categories: categories.map((c) => c.toEntity()).toList(),
  );
}
