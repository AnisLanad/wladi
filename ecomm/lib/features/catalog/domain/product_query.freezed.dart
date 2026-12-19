// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_query.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProductQuery {

 String? get q; String? get category; List<String> get brands; double? get minPrice; double? get maxPrice; List<String> get sizes; List<String> get colors; List<String> get fits; List<String> get seasons;/// Tranches d'âge Wladi (`0-2`, `3-5`…), Module 14 : produits de ces
/// tranches et produits « tous âges ».
 List<String> get ages; int? get minRating; bool get inStockOnly;/// Produits remisés (prix barré) — « Offres du jour », Module 12.
 bool get onSale;/// Produits d'une promotion en cours (écran Offres), Module 12.
 int? get promotion; ProductSort? get sort;
/// Create a copy of ProductQuery
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductQueryCopyWith<ProductQuery> get copyWith => _$ProductQueryCopyWithImpl<ProductQuery>(this as ProductQuery, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductQuery&&(identical(other.q, q) || other.q == q)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other.brands, brands)&&(identical(other.minPrice, minPrice) || other.minPrice == minPrice)&&(identical(other.maxPrice, maxPrice) || other.maxPrice == maxPrice)&&const DeepCollectionEquality().equals(other.sizes, sizes)&&const DeepCollectionEquality().equals(other.colors, colors)&&const DeepCollectionEquality().equals(other.fits, fits)&&const DeepCollectionEquality().equals(other.seasons, seasons)&&const DeepCollectionEquality().equals(other.ages, ages)&&(identical(other.minRating, minRating) || other.minRating == minRating)&&(identical(other.inStockOnly, inStockOnly) || other.inStockOnly == inStockOnly)&&(identical(other.onSale, onSale) || other.onSale == onSale)&&(identical(other.promotion, promotion) || other.promotion == promotion)&&(identical(other.sort, sort) || other.sort == sort));
}


@override
int get hashCode => Object.hash(runtimeType,q,category,const DeepCollectionEquality().hash(brands),minPrice,maxPrice,const DeepCollectionEquality().hash(sizes),const DeepCollectionEquality().hash(colors),const DeepCollectionEquality().hash(fits),const DeepCollectionEquality().hash(seasons),const DeepCollectionEquality().hash(ages),minRating,inStockOnly,onSale,promotion,sort);

@override
String toString() {
  return 'ProductQuery(q: $q, category: $category, brands: $brands, minPrice: $minPrice, maxPrice: $maxPrice, sizes: $sizes, colors: $colors, fits: $fits, seasons: $seasons, ages: $ages, minRating: $minRating, inStockOnly: $inStockOnly, onSale: $onSale, promotion: $promotion, sort: $sort)';
}


}

/// @nodoc
abstract mixin class $ProductQueryCopyWith<$Res>  {
  factory $ProductQueryCopyWith(ProductQuery value, $Res Function(ProductQuery) _then) = _$ProductQueryCopyWithImpl;
@useResult
$Res call({
 String? q, String? category, List<String> brands, double? minPrice, double? maxPrice, List<String> sizes, List<String> colors, List<String> fits, List<String> seasons, List<String> ages, int? minRating, bool inStockOnly, bool onSale, int? promotion, ProductSort? sort
});




}
/// @nodoc
class _$ProductQueryCopyWithImpl<$Res>
    implements $ProductQueryCopyWith<$Res> {
  _$ProductQueryCopyWithImpl(this._self, this._then);

  final ProductQuery _self;
  final $Res Function(ProductQuery) _then;

/// Create a copy of ProductQuery
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? q = freezed,Object? category = freezed,Object? brands = null,Object? minPrice = freezed,Object? maxPrice = freezed,Object? sizes = null,Object? colors = null,Object? fits = null,Object? seasons = null,Object? ages = null,Object? minRating = freezed,Object? inStockOnly = null,Object? onSale = null,Object? promotion = freezed,Object? sort = freezed,}) {
  return _then(_self.copyWith(
q: freezed == q ? _self.q : q // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,brands: null == brands ? _self.brands : brands // ignore: cast_nullable_to_non_nullable
as List<String>,minPrice: freezed == minPrice ? _self.minPrice : minPrice // ignore: cast_nullable_to_non_nullable
as double?,maxPrice: freezed == maxPrice ? _self.maxPrice : maxPrice // ignore: cast_nullable_to_non_nullable
as double?,sizes: null == sizes ? _self.sizes : sizes // ignore: cast_nullable_to_non_nullable
as List<String>,colors: null == colors ? _self.colors : colors // ignore: cast_nullable_to_non_nullable
as List<String>,fits: null == fits ? _self.fits : fits // ignore: cast_nullable_to_non_nullable
as List<String>,seasons: null == seasons ? _self.seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<String>,ages: null == ages ? _self.ages : ages // ignore: cast_nullable_to_non_nullable
as List<String>,minRating: freezed == minRating ? _self.minRating : minRating // ignore: cast_nullable_to_non_nullable
as int?,inStockOnly: null == inStockOnly ? _self.inStockOnly : inStockOnly // ignore: cast_nullable_to_non_nullable
as bool,onSale: null == onSale ? _self.onSale : onSale // ignore: cast_nullable_to_non_nullable
as bool,promotion: freezed == promotion ? _self.promotion : promotion // ignore: cast_nullable_to_non_nullable
as int?,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as ProductSort?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductQuery].
extension ProductQueryPatterns on ProductQuery {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductQuery value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductQuery() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductQuery value)  $default,){
final _that = this;
switch (_that) {
case _ProductQuery():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductQuery value)?  $default,){
final _that = this;
switch (_that) {
case _ProductQuery() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? q,  String? category,  List<String> brands,  double? minPrice,  double? maxPrice,  List<String> sizes,  List<String> colors,  List<String> fits,  List<String> seasons,  List<String> ages,  int? minRating,  bool inStockOnly,  bool onSale,  int? promotion,  ProductSort? sort)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductQuery() when $default != null:
return $default(_that.q,_that.category,_that.brands,_that.minPrice,_that.maxPrice,_that.sizes,_that.colors,_that.fits,_that.seasons,_that.ages,_that.minRating,_that.inStockOnly,_that.onSale,_that.promotion,_that.sort);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? q,  String? category,  List<String> brands,  double? minPrice,  double? maxPrice,  List<String> sizes,  List<String> colors,  List<String> fits,  List<String> seasons,  List<String> ages,  int? minRating,  bool inStockOnly,  bool onSale,  int? promotion,  ProductSort? sort)  $default,) {final _that = this;
switch (_that) {
case _ProductQuery():
return $default(_that.q,_that.category,_that.brands,_that.minPrice,_that.maxPrice,_that.sizes,_that.colors,_that.fits,_that.seasons,_that.ages,_that.minRating,_that.inStockOnly,_that.onSale,_that.promotion,_that.sort);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? q,  String? category,  List<String> brands,  double? minPrice,  double? maxPrice,  List<String> sizes,  List<String> colors,  List<String> fits,  List<String> seasons,  List<String> ages,  int? minRating,  bool inStockOnly,  bool onSale,  int? promotion,  ProductSort? sort)?  $default,) {final _that = this;
switch (_that) {
case _ProductQuery() when $default != null:
return $default(_that.q,_that.category,_that.brands,_that.minPrice,_that.maxPrice,_that.sizes,_that.colors,_that.fits,_that.seasons,_that.ages,_that.minRating,_that.inStockOnly,_that.onSale,_that.promotion,_that.sort);case _:
  return null;

}
}

}

/// @nodoc


class _ProductQuery extends ProductQuery {
  const _ProductQuery({this.q, this.category, final  List<String> brands = const <String>[], this.minPrice, this.maxPrice, final  List<String> sizes = const <String>[], final  List<String> colors = const <String>[], final  List<String> fits = const <String>[], final  List<String> seasons = const <String>[], final  List<String> ages = const <String>[], this.minRating, this.inStockOnly = false, this.onSale = false, this.promotion, this.sort}): _brands = brands,_sizes = sizes,_colors = colors,_fits = fits,_seasons = seasons,_ages = ages,super._();
  

@override final  String? q;
@override final  String? category;
 final  List<String> _brands;
@override@JsonKey() List<String> get brands {
  if (_brands is EqualUnmodifiableListView) return _brands;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_brands);
}

@override final  double? minPrice;
@override final  double? maxPrice;
 final  List<String> _sizes;
@override@JsonKey() List<String> get sizes {
  if (_sizes is EqualUnmodifiableListView) return _sizes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sizes);
}

 final  List<String> _colors;
@override@JsonKey() List<String> get colors {
  if (_colors is EqualUnmodifiableListView) return _colors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_colors);
}

 final  List<String> _fits;
@override@JsonKey() List<String> get fits {
  if (_fits is EqualUnmodifiableListView) return _fits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fits);
}

 final  List<String> _seasons;
@override@JsonKey() List<String> get seasons {
  if (_seasons is EqualUnmodifiableListView) return _seasons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_seasons);
}

/// Tranches d'âge Wladi (`0-2`, `3-5`…), Module 14 : produits de ces
/// tranches et produits « tous âges ».
 final  List<String> _ages;
/// Tranches d'âge Wladi (`0-2`, `3-5`…), Module 14 : produits de ces
/// tranches et produits « tous âges ».
@override@JsonKey() List<String> get ages {
  if (_ages is EqualUnmodifiableListView) return _ages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ages);
}

@override final  int? minRating;
@override@JsonKey() final  bool inStockOnly;
/// Produits remisés (prix barré) — « Offres du jour », Module 12.
@override@JsonKey() final  bool onSale;
/// Produits d'une promotion en cours (écran Offres), Module 12.
@override final  int? promotion;
@override final  ProductSort? sort;

/// Create a copy of ProductQuery
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductQueryCopyWith<_ProductQuery> get copyWith => __$ProductQueryCopyWithImpl<_ProductQuery>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductQuery&&(identical(other.q, q) || other.q == q)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other._brands, _brands)&&(identical(other.minPrice, minPrice) || other.minPrice == minPrice)&&(identical(other.maxPrice, maxPrice) || other.maxPrice == maxPrice)&&const DeepCollectionEquality().equals(other._sizes, _sizes)&&const DeepCollectionEquality().equals(other._colors, _colors)&&const DeepCollectionEquality().equals(other._fits, _fits)&&const DeepCollectionEquality().equals(other._seasons, _seasons)&&const DeepCollectionEquality().equals(other._ages, _ages)&&(identical(other.minRating, minRating) || other.minRating == minRating)&&(identical(other.inStockOnly, inStockOnly) || other.inStockOnly == inStockOnly)&&(identical(other.onSale, onSale) || other.onSale == onSale)&&(identical(other.promotion, promotion) || other.promotion == promotion)&&(identical(other.sort, sort) || other.sort == sort));
}


@override
int get hashCode => Object.hash(runtimeType,q,category,const DeepCollectionEquality().hash(_brands),minPrice,maxPrice,const DeepCollectionEquality().hash(_sizes),const DeepCollectionEquality().hash(_colors),const DeepCollectionEquality().hash(_fits),const DeepCollectionEquality().hash(_seasons),const DeepCollectionEquality().hash(_ages),minRating,inStockOnly,onSale,promotion,sort);

@override
String toString() {
  return 'ProductQuery(q: $q, category: $category, brands: $brands, minPrice: $minPrice, maxPrice: $maxPrice, sizes: $sizes, colors: $colors, fits: $fits, seasons: $seasons, ages: $ages, minRating: $minRating, inStockOnly: $inStockOnly, onSale: $onSale, promotion: $promotion, sort: $sort)';
}


}

/// @nodoc
abstract mixin class _$ProductQueryCopyWith<$Res> implements $ProductQueryCopyWith<$Res> {
  factory _$ProductQueryCopyWith(_ProductQuery value, $Res Function(_ProductQuery) _then) = __$ProductQueryCopyWithImpl;
@override @useResult
$Res call({
 String? q, String? category, List<String> brands, double? minPrice, double? maxPrice, List<String> sizes, List<String> colors, List<String> fits, List<String> seasons, List<String> ages, int? minRating, bool inStockOnly, bool onSale, int? promotion, ProductSort? sort
});




}
/// @nodoc
class __$ProductQueryCopyWithImpl<$Res>
    implements _$ProductQueryCopyWith<$Res> {
  __$ProductQueryCopyWithImpl(this._self, this._then);

  final _ProductQuery _self;
  final $Res Function(_ProductQuery) _then;

/// Create a copy of ProductQuery
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? q = freezed,Object? category = freezed,Object? brands = null,Object? minPrice = freezed,Object? maxPrice = freezed,Object? sizes = null,Object? colors = null,Object? fits = null,Object? seasons = null,Object? ages = null,Object? minRating = freezed,Object? inStockOnly = null,Object? onSale = null,Object? promotion = freezed,Object? sort = freezed,}) {
  return _then(_ProductQuery(
q: freezed == q ? _self.q : q // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,brands: null == brands ? _self._brands : brands // ignore: cast_nullable_to_non_nullable
as List<String>,minPrice: freezed == minPrice ? _self.minPrice : minPrice // ignore: cast_nullable_to_non_nullable
as double?,maxPrice: freezed == maxPrice ? _self.maxPrice : maxPrice // ignore: cast_nullable_to_non_nullable
as double?,sizes: null == sizes ? _self._sizes : sizes // ignore: cast_nullable_to_non_nullable
as List<String>,colors: null == colors ? _self._colors : colors // ignore: cast_nullable_to_non_nullable
as List<String>,fits: null == fits ? _self._fits : fits // ignore: cast_nullable_to_non_nullable
as List<String>,seasons: null == seasons ? _self._seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<String>,ages: null == ages ? _self._ages : ages // ignore: cast_nullable_to_non_nullable
as List<String>,minRating: freezed == minRating ? _self.minRating : minRating // ignore: cast_nullable_to_non_nullable
as int?,inStockOnly: null == inStockOnly ? _self.inStockOnly : inStockOnly // ignore: cast_nullable_to_non_nullable
as bool,onSale: null == onSale ? _self.onSale : onSale // ignore: cast_nullable_to_non_nullable
as bool,promotion: freezed == promotion ? _self.promotion : promotion // ignore: cast_nullable_to_non_nullable
as int?,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as ProductSort?,
  ));
}


}

// dart format on
