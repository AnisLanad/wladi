// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CategoryModel _$CategoryModelFromJson(Map<String, dynamic> json) =>
    _CategoryModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      slug: json['slug'] as String,
      image: json['image'] as String?,
      parent: json['parent'] == null
          ? null
          : CategoryModel.fromJson(json['parent'] as Map<String, dynamic>),
      children:
          (json['children'] as List<dynamic>?)
              ?.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <CategoryModel>[],
    );

Map<String, dynamic> _$CategoryModelToJson(_CategoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'image': instance.image,
      'parent': instance.parent,
      'children': instance.children,
    };

_BrandModel _$BrandModelFromJson(Map<String, dynamic> json) => _BrandModel(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  slug: json['slug'] as String,
  logo: json['logo'] as String?,
);

Map<String, dynamic> _$BrandModelToJson(_BrandModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'logo': instance.logo,
    };

_ColorModel _$ColorModelFromJson(Map<String, dynamic> json) => _ColorModel(
  name: json['name'] as String,
  hex: json['hex'] as String? ?? '',
);

Map<String, dynamic> _$ColorModelToJson(_ColorModel instance) =>
    <String, dynamic>{'name': instance.name, 'hex': instance.hex};

_ProductCardModel _$ProductCardModelFromJson(Map<String, dynamic> json) =>
    _ProductCardModel(
      id: json['id'] as String,
      slug: json['slug'] as String,
      name: json['name'] as String,
      category: json['category'] == null
          ? null
          : CategoryModel.fromJson(json['category'] as Map<String, dynamic>),
      brand: json['brand'] == null
          ? null
          : BrandModel.fromJson(json['brand'] as Map<String, dynamic>),
      price: _money(json['price']),
      compareAtPrice: _moneyOrNull(json['compare_at_price']),
      discountPercent: (json['discount_percent'] as num?)?.toInt() ?? 0,
      image: json['image'] as String?,
      thumbnail: json['thumbnail'] as String?,
      ratingAvg: json['rating_avg'] == null ? 0 : _money(json['rating_avg']),
      ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
      soldCount: (json['sold_count'] as num?)?.toInt() ?? 0,
      stockStatus: json['stock_status'] as String? ?? 'in_stock',
      isFavorite: json['is_favorite'] as bool? ?? false,
    );

Map<String, dynamic> _$ProductCardModelToJson(_ProductCardModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'name': instance.name,
      'category': instance.category,
      'brand': instance.brand,
      'price': instance.price,
      'compare_at_price': instance.compareAtPrice,
      'discount_percent': instance.discountPercent,
      'image': instance.image,
      'thumbnail': instance.thumbnail,
      'rating_avg': instance.ratingAvg,
      'rating_count': instance.ratingCount,
      'sold_count': instance.soldCount,
      'stock_status': instance.stockStatus,
      'is_favorite': instance.isFavorite,
    };

_ProductImageModel _$ProductImageModelFromJson(Map<String, dynamic> json) =>
    _ProductImageModel(
      image: json['image'] as String,
      thumbnail: json['thumbnail'] as String?,
      position: (json['position'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$ProductImageModelToJson(_ProductImageModel instance) =>
    <String, dynamic>{
      'image': instance.image,
      'thumbnail': instance.thumbnail,
      'position': instance.position,
    };

_ProductAttributeModel _$ProductAttributeModelFromJson(
  Map<String, dynamic> json,
) => _ProductAttributeModel(
  name: json['name'] as String,
  value: json['value'] as String? ?? '',
  position: (json['position'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$ProductAttributeModelToJson(
  _ProductAttributeModel instance,
) => <String, dynamic>{
  'name': instance.name,
  'value': instance.value,
  'position': instance.position,
};

_ProductVariantModel _$ProductVariantModelFromJson(Map<String, dynamic> json) =>
    _ProductVariantModel(
      id: (json['id'] as num).toInt(),
      options:
          json['options'] as Map<String, dynamic>? ?? const <String, dynamic>{},
      sku: json['sku'] as String? ?? '',
      effectivePrice: _money(json['effective_price']),
      stock: (json['stock'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$ProductVariantModelToJson(
  _ProductVariantModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'options': instance.options,
  'sku': instance.sku,
  'effective_price': instance.effectivePrice,
  'stock': instance.stock,
};

_ProductDetailModel _$ProductDetailModelFromJson(
  Map<String, dynamic> json,
) => _ProductDetailModel(
  id: json['id'] as String,
  slug: json['slug'] as String,
  name: json['name'] as String,
  category: json['category'] == null
      ? null
      : CategoryModel.fromJson(json['category'] as Map<String, dynamic>),
  brand: json['brand'] == null
      ? null
      : BrandModel.fromJson(json['brand'] as Map<String, dynamic>),
  price: _money(json['price']),
  compareAtPrice: _moneyOrNull(json['compare_at_price']),
  discountPercent: (json['discount_percent'] as num?)?.toInt() ?? 0,
  image: json['image'] as String?,
  thumbnail: json['thumbnail'] as String?,
  ratingAvg: json['rating_avg'] == null ? 0 : _money(json['rating_avg']),
  ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
  soldCount: (json['sold_count'] as num?)?.toInt() ?? 0,
  stockStatus: json['stock_status'] as String? ?? 'in_stock',
  isFavorite: json['is_favorite'] as bool? ?? false,
  description: json['description'] as String? ?? '',
  sku: json['sku'] as String? ?? '',
  stock: (json['stock'] as num?)?.toInt() ?? 0,
  allowBackorder: json['allow_backorder'] as bool? ?? false,
  backorderLeadTime: (json['backorder_lead_time'] as num?)?.toInt(),
  videoUrl: json['video_url'] as String? ?? '',
  fit: json['fit'] as String? ?? '',
  season: json['season'] as String? ?? '',
  images:
      (json['images'] as List<dynamic>?)
          ?.map((e) => ProductImageModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ProductImageModel>[],
  attributes:
      (json['attributes'] as List<dynamic>?)
          ?.map(
            (e) => ProductAttributeModel.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <ProductAttributeModel>[],
  variants:
      (json['variants'] as List<dynamic>?)
          ?.map((e) => ProductVariantModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ProductVariantModel>[],
  sizes:
      (json['sizes'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  colors:
      (json['colors'] as List<dynamic>?)
          ?.map((e) => ColorModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ColorModel>[],
  similar:
      (json['similar'] as List<dynamic>?)
          ?.map((e) => ProductCardModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ProductCardModel>[],
);

Map<String, dynamic> _$ProductDetailModelToJson(_ProductDetailModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slug': instance.slug,
      'name': instance.name,
      'category': instance.category,
      'brand': instance.brand,
      'price': instance.price,
      'compare_at_price': instance.compareAtPrice,
      'discount_percent': instance.discountPercent,
      'image': instance.image,
      'thumbnail': instance.thumbnail,
      'rating_avg': instance.ratingAvg,
      'rating_count': instance.ratingCount,
      'sold_count': instance.soldCount,
      'stock_status': instance.stockStatus,
      'is_favorite': instance.isFavorite,
      'description': instance.description,
      'sku': instance.sku,
      'stock': instance.stock,
      'allow_backorder': instance.allowBackorder,
      'backorder_lead_time': instance.backorderLeadTime,
      'video_url': instance.videoUrl,
      'fit': instance.fit,
      'season': instance.season,
      'images': instance.images,
      'attributes': instance.attributes,
      'variants': instance.variants,
      'sizes': instance.sizes,
      'colors': instance.colors,
      'similar': instance.similar,
    };

_HomeTabModel _$HomeTabModelFromJson(Map<String, dynamic> json) =>
    _HomeTabModel(slug: json['slug'] as String, name: json['name'] as String);

Map<String, dynamic> _$HomeTabModelToJson(_HomeTabModel instance) =>
    <String, dynamic>{'slug': instance.slug, 'name': instance.name};

_BannerModel _$BannerModelFromJson(Map<String, dynamic> json) => _BannerModel(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String? ?? '',
  subtitle: json['subtitle'] as String? ?? '',
  image: json['image'] as String?,
  link: json['link'] as String? ?? '',
  position: (json['position'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$BannerModelToJson(_BannerModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'subtitle': instance.subtitle,
      'image': instance.image,
      'link': instance.link,
      'position': instance.position,
    };

_PromoStripModel _$PromoStripModelFromJson(Map<String, dynamic> json) =>
    _PromoStripModel(
      text: json['text'] as String? ?? '',
      link: json['link'] as String? ?? '',
    );

Map<String, dynamic> _$PromoStripModelToJson(_PromoStripModel instance) =>
    <String, dynamic>{'text': instance.text, 'link': instance.link};

_HomeFeedModel _$HomeFeedModelFromJson(Map<String, dynamic> json) =>
    _HomeFeedModel(
      tabs:
          (json['tabs'] as List<dynamic>?)
              ?.map((e) => HomeTabModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <HomeTabModel>[],
      banners:
          (json['banners'] as List<dynamic>?)
              ?.map((e) => BannerModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <BannerModel>[],
      promoStrip: json['promo_strip'] == null
          ? null
          : PromoStripModel.fromJson(
              json['promo_strip'] as Map<String, dynamic>,
            ),
      categories:
          (json['categories'] as List<dynamic>?)
              ?.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <CategoryModel>[],
      newProducts:
          (json['new_products'] as List<dynamic>?)
              ?.map((e) => ProductCardModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ProductCardModel>[],
      dailyDeals:
          (json['daily_deals'] as List<dynamic>?)
              ?.map((e) => ProductCardModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ProductCardModel>[],
      bestSellers:
          (json['best_sellers'] as List<dynamic>?)
              ?.map((e) => ProductCardModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ProductCardModel>[],
      forYou:
          (json['for_you'] as List<dynamic>?)
              ?.map((e) => ProductCardModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );

Map<String, dynamic> _$HomeFeedModelToJson(_HomeFeedModel instance) =>
    <String, dynamic>{
      'tabs': instance.tabs,
      'banners': instance.banners,
      'promo_strip': instance.promoStrip,
      'categories': instance.categories,
      'new_products': instance.newProducts,
      'daily_deals': instance.dailyDeals,
      'best_sellers': instance.bestSellers,
      'for_you': instance.forYou,
    };

_PriceBoundsModel _$PriceBoundsModelFromJson(Map<String, dynamic> json) =>
    _PriceBoundsModel(
      min: json['min'] == null ? 0 : _money(json['min']),
      max: json['max'] == null ? 0 : _money(json['max']),
    );

Map<String, dynamic> _$PriceBoundsModelToJson(_PriceBoundsModel instance) =>
    <String, dynamic>{'min': instance.min, 'max': instance.max};

_ProductFacetsModel _$ProductFacetsModelFromJson(Map<String, dynamic> json) =>
    _ProductFacetsModel(
      brands:
          (json['brands'] as List<dynamic>?)
              ?.map((e) => BrandModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <BrandModel>[],
      sizes:
          (json['sizes'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const <String>[],
      colors:
          (json['colors'] as List<dynamic>?)
              ?.map((e) => ColorModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ColorModel>[],
      fits:
          (json['fits'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const <String>[],
      seasons:
          (json['seasons'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      ageRanges:
          (json['age_ranges'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      price: json['price'] == null
          ? null
          : PriceBoundsModel.fromJson(json['price'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ProductFacetsModelToJson(_ProductFacetsModel instance) =>
    <String, dynamic>{
      'brands': instance.brands,
      'sizes': instance.sizes,
      'colors': instance.colors,
      'fits': instance.fits,
      'seasons': instance.seasons,
      'age_ranges': instance.ageRanges,
      'price': instance.price,
    };

_SearchSuggestionsModel _$SearchSuggestionsModelFromJson(
  Map<String, dynamic> json,
) => _SearchSuggestionsModel(
  products:
      (json['products'] as List<dynamic>?)
          ?.map((e) => ProductCardModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ProductCardModel>[],
  categories:
      (json['categories'] as List<dynamic>?)
          ?.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <CategoryModel>[],
);

Map<String, dynamic> _$SearchSuggestionsModelToJson(
  _SearchSuggestionsModel instance,
) => <String, dynamic>{
  'products': instance.products,
  'categories': instance.categories,
};
