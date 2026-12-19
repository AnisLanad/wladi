// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog_entities.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Category {

 int get id; String get name; String get slug; String? get imageUrl; Category? get parent; List<Category> get children;
/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryCopyWith<Category> get copyWith => _$CategoryCopyWithImpl<Category>(this as Category, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Category&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.parent, parent) || other.parent == parent)&&const DeepCollectionEquality().equals(other.children, children));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,slug,imageUrl,parent,const DeepCollectionEquality().hash(children));

@override
String toString() {
  return 'Category(id: $id, name: $name, slug: $slug, imageUrl: $imageUrl, parent: $parent, children: $children)';
}


}

/// @nodoc
abstract mixin class $CategoryCopyWith<$Res>  {
  factory $CategoryCopyWith(Category value, $Res Function(Category) _then) = _$CategoryCopyWithImpl;
@useResult
$Res call({
 int id, String name, String slug, String? imageUrl, Category? parent, List<Category> children
});


$CategoryCopyWith<$Res>? get parent;

}
/// @nodoc
class _$CategoryCopyWithImpl<$Res>
    implements $CategoryCopyWith<$Res> {
  _$CategoryCopyWithImpl(this._self, this._then);

  final Category _self;
  final $Res Function(Category) _then;

/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? imageUrl = freezed,Object? parent = freezed,Object? children = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,parent: freezed == parent ? _self.parent : parent // ignore: cast_nullable_to_non_nullable
as Category?,children: null == children ? _self.children : children // ignore: cast_nullable_to_non_nullable
as List<Category>,
  ));
}
/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryCopyWith<$Res>? get parent {
    if (_self.parent == null) {
    return null;
  }

  return $CategoryCopyWith<$Res>(_self.parent!, (value) {
    return _then(_self.copyWith(parent: value));
  });
}
}


/// Adds pattern-matching-related methods to [Category].
extension CategoryPatterns on Category {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Category value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Category() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Category value)  $default,){
final _that = this;
switch (_that) {
case _Category():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Category value)?  $default,){
final _that = this;
switch (_that) {
case _Category() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String slug,  String? imageUrl,  Category? parent,  List<Category> children)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Category() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.imageUrl,_that.parent,_that.children);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String slug,  String? imageUrl,  Category? parent,  List<Category> children)  $default,) {final _that = this;
switch (_that) {
case _Category():
return $default(_that.id,_that.name,_that.slug,_that.imageUrl,_that.parent,_that.children);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String slug,  String? imageUrl,  Category? parent,  List<Category> children)?  $default,) {final _that = this;
switch (_that) {
case _Category() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.imageUrl,_that.parent,_that.children);case _:
  return null;

}
}

}

/// @nodoc


class _Category implements Category {
  const _Category({required this.id, required this.name, required this.slug, this.imageUrl, this.parent, final  List<Category> children = const <Category>[]}): _children = children;
  

@override final  int id;
@override final  String name;
@override final  String slug;
@override final  String? imageUrl;
@override final  Category? parent;
 final  List<Category> _children;
@override@JsonKey() List<Category> get children {
  if (_children is EqualUnmodifiableListView) return _children;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_children);
}


/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategoryCopyWith<_Category> get copyWith => __$CategoryCopyWithImpl<_Category>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Category&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.parent, parent) || other.parent == parent)&&const DeepCollectionEquality().equals(other._children, _children));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,slug,imageUrl,parent,const DeepCollectionEquality().hash(_children));

@override
String toString() {
  return 'Category(id: $id, name: $name, slug: $slug, imageUrl: $imageUrl, parent: $parent, children: $children)';
}


}

/// @nodoc
abstract mixin class _$CategoryCopyWith<$Res> implements $CategoryCopyWith<$Res> {
  factory _$CategoryCopyWith(_Category value, $Res Function(_Category) _then) = __$CategoryCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String slug, String? imageUrl, Category? parent, List<Category> children
});


@override $CategoryCopyWith<$Res>? get parent;

}
/// @nodoc
class __$CategoryCopyWithImpl<$Res>
    implements _$CategoryCopyWith<$Res> {
  __$CategoryCopyWithImpl(this._self, this._then);

  final _Category _self;
  final $Res Function(_Category) _then;

/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? imageUrl = freezed,Object? parent = freezed,Object? children = null,}) {
  return _then(_Category(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,parent: freezed == parent ? _self.parent : parent // ignore: cast_nullable_to_non_nullable
as Category?,children: null == children ? _self._children : children // ignore: cast_nullable_to_non_nullable
as List<Category>,
  ));
}

/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryCopyWith<$Res>? get parent {
    if (_self.parent == null) {
    return null;
  }

  return $CategoryCopyWith<$Res>(_self.parent!, (value) {
    return _then(_self.copyWith(parent: value));
  });
}
}

/// @nodoc
mixin _$Brand {

 int get id; String get name; String get slug; String? get logoUrl;
/// Create a copy of Brand
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandCopyWith<Brand> get copyWith => _$BrandCopyWithImpl<Brand>(this as Brand, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Brand&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,slug,logoUrl);

@override
String toString() {
  return 'Brand(id: $id, name: $name, slug: $slug, logoUrl: $logoUrl)';
}


}

/// @nodoc
abstract mixin class $BrandCopyWith<$Res>  {
  factory $BrandCopyWith(Brand value, $Res Function(Brand) _then) = _$BrandCopyWithImpl;
@useResult
$Res call({
 int id, String name, String slug, String? logoUrl
});




}
/// @nodoc
class _$BrandCopyWithImpl<$Res>
    implements $BrandCopyWith<$Res> {
  _$BrandCopyWithImpl(this._self, this._then);

  final Brand _self;
  final $Res Function(Brand) _then;

/// Create a copy of Brand
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? logoUrl = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Brand].
extension BrandPatterns on Brand {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Brand value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Brand() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Brand value)  $default,){
final _that = this;
switch (_that) {
case _Brand():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Brand value)?  $default,){
final _that = this;
switch (_that) {
case _Brand() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String slug,  String? logoUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Brand() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.logoUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String slug,  String? logoUrl)  $default,) {final _that = this;
switch (_that) {
case _Brand():
return $default(_that.id,_that.name,_that.slug,_that.logoUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String slug,  String? logoUrl)?  $default,) {final _that = this;
switch (_that) {
case _Brand() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.logoUrl);case _:
  return null;

}
}

}

/// @nodoc


class _Brand implements Brand {
  const _Brand({required this.id, required this.name, required this.slug, this.logoUrl});
  

@override final  int id;
@override final  String name;
@override final  String slug;
@override final  String? logoUrl;

/// Create a copy of Brand
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BrandCopyWith<_Brand> get copyWith => __$BrandCopyWithImpl<_Brand>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Brand&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,slug,logoUrl);

@override
String toString() {
  return 'Brand(id: $id, name: $name, slug: $slug, logoUrl: $logoUrl)';
}


}

/// @nodoc
abstract mixin class _$BrandCopyWith<$Res> implements $BrandCopyWith<$Res> {
  factory _$BrandCopyWith(_Brand value, $Res Function(_Brand) _then) = __$BrandCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String slug, String? logoUrl
});




}
/// @nodoc
class __$BrandCopyWithImpl<$Res>
    implements _$BrandCopyWith<$Res> {
  __$BrandCopyWithImpl(this._self, this._then);

  final _Brand _self;
  final $Res Function(_Brand) _then;

/// Create a copy of Brand
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? logoUrl = freezed,}) {
  return _then(_Brand(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$Product {

 String get id; String get slug; String get name; Category? get category; Brand? get brand; double get price; double? get compareAtPrice; int get discountPercent; String? get imageUrl; String? get thumbnailUrl; double get ratingAvg; int get ratingCount; int get soldCount; StockStatus get stockStatus; bool get isFavorite;
/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductCopyWith<Product> get copyWith => _$ProductCopyWithImpl<Product>(this as Product, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Product&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.brand, brand) || other.brand == brand)&&(identical(other.price, price) || other.price == price)&&(identical(other.compareAtPrice, compareAtPrice) || other.compareAtPrice == compareAtPrice)&&(identical(other.discountPercent, discountPercent) || other.discountPercent == discountPercent)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.ratingAvg, ratingAvg) || other.ratingAvg == ratingAvg)&&(identical(other.ratingCount, ratingCount) || other.ratingCount == ratingCount)&&(identical(other.soldCount, soldCount) || other.soldCount == soldCount)&&(identical(other.stockStatus, stockStatus) || other.stockStatus == stockStatus)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite));
}


@override
int get hashCode => Object.hash(runtimeType,id,slug,name,category,brand,price,compareAtPrice,discountPercent,imageUrl,thumbnailUrl,ratingAvg,ratingCount,soldCount,stockStatus,isFavorite);

@override
String toString() {
  return 'Product(id: $id, slug: $slug, name: $name, category: $category, brand: $brand, price: $price, compareAtPrice: $compareAtPrice, discountPercent: $discountPercent, imageUrl: $imageUrl, thumbnailUrl: $thumbnailUrl, ratingAvg: $ratingAvg, ratingCount: $ratingCount, soldCount: $soldCount, stockStatus: $stockStatus, isFavorite: $isFavorite)';
}


}

/// @nodoc
abstract mixin class $ProductCopyWith<$Res>  {
  factory $ProductCopyWith(Product value, $Res Function(Product) _then) = _$ProductCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String name, Category? category, Brand? brand, double price, double? compareAtPrice, int discountPercent, String? imageUrl, String? thumbnailUrl, double ratingAvg, int ratingCount, int soldCount, StockStatus stockStatus, bool isFavorite
});


$CategoryCopyWith<$Res>? get category;$BrandCopyWith<$Res>? get brand;

}
/// @nodoc
class _$ProductCopyWithImpl<$Res>
    implements $ProductCopyWith<$Res> {
  _$ProductCopyWithImpl(this._self, this._then);

  final Product _self;
  final $Res Function(Product) _then;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? category = freezed,Object? brand = freezed,Object? price = null,Object? compareAtPrice = freezed,Object? discountPercent = null,Object? imageUrl = freezed,Object? thumbnailUrl = freezed,Object? ratingAvg = null,Object? ratingCount = null,Object? soldCount = null,Object? stockStatus = null,Object? isFavorite = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as Category?,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as Brand?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,compareAtPrice: freezed == compareAtPrice ? _self.compareAtPrice : compareAtPrice // ignore: cast_nullable_to_non_nullable
as double?,discountPercent: null == discountPercent ? _self.discountPercent : discountPercent // ignore: cast_nullable_to_non_nullable
as int,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,ratingCount: null == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int,soldCount: null == soldCount ? _self.soldCount : soldCount // ignore: cast_nullable_to_non_nullable
as int,stockStatus: null == stockStatus ? _self.stockStatus : stockStatus // ignore: cast_nullable_to_non_nullable
as StockStatus,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $CategoryCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BrandCopyWith<$Res>? get brand {
    if (_self.brand == null) {
    return null;
  }

  return $BrandCopyWith<$Res>(_self.brand!, (value) {
    return _then(_self.copyWith(brand: value));
  });
}
}


/// Adds pattern-matching-related methods to [Product].
extension ProductPatterns on Product {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Product value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Product() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Product value)  $default,){
final _that = this;
switch (_that) {
case _Product():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Product value)?  $default,){
final _that = this;
switch (_that) {
case _Product() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  Category? category,  Brand? brand,  double price,  double? compareAtPrice,  int discountPercent,  String? imageUrl,  String? thumbnailUrl,  double ratingAvg,  int ratingCount,  int soldCount,  StockStatus stockStatus,  bool isFavorite)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.category,_that.brand,_that.price,_that.compareAtPrice,_that.discountPercent,_that.imageUrl,_that.thumbnailUrl,_that.ratingAvg,_that.ratingCount,_that.soldCount,_that.stockStatus,_that.isFavorite);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  Category? category,  Brand? brand,  double price,  double? compareAtPrice,  int discountPercent,  String? imageUrl,  String? thumbnailUrl,  double ratingAvg,  int ratingCount,  int soldCount,  StockStatus stockStatus,  bool isFavorite)  $default,) {final _that = this;
switch (_that) {
case _Product():
return $default(_that.id,_that.slug,_that.name,_that.category,_that.brand,_that.price,_that.compareAtPrice,_that.discountPercent,_that.imageUrl,_that.thumbnailUrl,_that.ratingAvg,_that.ratingCount,_that.soldCount,_that.stockStatus,_that.isFavorite);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String name,  Category? category,  Brand? brand,  double price,  double? compareAtPrice,  int discountPercent,  String? imageUrl,  String? thumbnailUrl,  double ratingAvg,  int ratingCount,  int soldCount,  StockStatus stockStatus,  bool isFavorite)?  $default,) {final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.category,_that.brand,_that.price,_that.compareAtPrice,_that.discountPercent,_that.imageUrl,_that.thumbnailUrl,_that.ratingAvg,_that.ratingCount,_that.soldCount,_that.stockStatus,_that.isFavorite);case _:
  return null;

}
}

}

/// @nodoc


class _Product extends Product {
  const _Product({required this.id, required this.slug, required this.name, this.category, this.brand, required this.price, this.compareAtPrice, this.discountPercent = 0, this.imageUrl, this.thumbnailUrl, this.ratingAvg = 0, this.ratingCount = 0, this.soldCount = 0, this.stockStatus = StockStatus.inStock, this.isFavorite = false}): super._();
  

@override final  String id;
@override final  String slug;
@override final  String name;
@override final  Category? category;
@override final  Brand? brand;
@override final  double price;
@override final  double? compareAtPrice;
@override@JsonKey() final  int discountPercent;
@override final  String? imageUrl;
@override final  String? thumbnailUrl;
@override@JsonKey() final  double ratingAvg;
@override@JsonKey() final  int ratingCount;
@override@JsonKey() final  int soldCount;
@override@JsonKey() final  StockStatus stockStatus;
@override@JsonKey() final  bool isFavorite;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductCopyWith<_Product> get copyWith => __$ProductCopyWithImpl<_Product>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Product&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.brand, brand) || other.brand == brand)&&(identical(other.price, price) || other.price == price)&&(identical(other.compareAtPrice, compareAtPrice) || other.compareAtPrice == compareAtPrice)&&(identical(other.discountPercent, discountPercent) || other.discountPercent == discountPercent)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.ratingAvg, ratingAvg) || other.ratingAvg == ratingAvg)&&(identical(other.ratingCount, ratingCount) || other.ratingCount == ratingCount)&&(identical(other.soldCount, soldCount) || other.soldCount == soldCount)&&(identical(other.stockStatus, stockStatus) || other.stockStatus == stockStatus)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite));
}


@override
int get hashCode => Object.hash(runtimeType,id,slug,name,category,brand,price,compareAtPrice,discountPercent,imageUrl,thumbnailUrl,ratingAvg,ratingCount,soldCount,stockStatus,isFavorite);

@override
String toString() {
  return 'Product(id: $id, slug: $slug, name: $name, category: $category, brand: $brand, price: $price, compareAtPrice: $compareAtPrice, discountPercent: $discountPercent, imageUrl: $imageUrl, thumbnailUrl: $thumbnailUrl, ratingAvg: $ratingAvg, ratingCount: $ratingCount, soldCount: $soldCount, stockStatus: $stockStatus, isFavorite: $isFavorite)';
}


}

/// @nodoc
abstract mixin class _$ProductCopyWith<$Res> implements $ProductCopyWith<$Res> {
  factory _$ProductCopyWith(_Product value, $Res Function(_Product) _then) = __$ProductCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String name, Category? category, Brand? brand, double price, double? compareAtPrice, int discountPercent, String? imageUrl, String? thumbnailUrl, double ratingAvg, int ratingCount, int soldCount, StockStatus stockStatus, bool isFavorite
});


@override $CategoryCopyWith<$Res>? get category;@override $BrandCopyWith<$Res>? get brand;

}
/// @nodoc
class __$ProductCopyWithImpl<$Res>
    implements _$ProductCopyWith<$Res> {
  __$ProductCopyWithImpl(this._self, this._then);

  final _Product _self;
  final $Res Function(_Product) _then;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? category = freezed,Object? brand = freezed,Object? price = null,Object? compareAtPrice = freezed,Object? discountPercent = null,Object? imageUrl = freezed,Object? thumbnailUrl = freezed,Object? ratingAvg = null,Object? ratingCount = null,Object? soldCount = null,Object? stockStatus = null,Object? isFavorite = null,}) {
  return _then(_Product(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as Category?,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as Brand?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,compareAtPrice: freezed == compareAtPrice ? _self.compareAtPrice : compareAtPrice // ignore: cast_nullable_to_non_nullable
as double?,discountPercent: null == discountPercent ? _self.discountPercent : discountPercent // ignore: cast_nullable_to_non_nullable
as int,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,ratingCount: null == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int,soldCount: null == soldCount ? _self.soldCount : soldCount // ignore: cast_nullable_to_non_nullable
as int,stockStatus: null == stockStatus ? _self.stockStatus : stockStatus // ignore: cast_nullable_to_non_nullable
as StockStatus,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $CategoryCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BrandCopyWith<$Res>? get brand {
    if (_self.brand == null) {
    return null;
  }

  return $BrandCopyWith<$Res>(_self.brand!, (value) {
    return _then(_self.copyWith(brand: value));
  });
}
}

/// @nodoc
mixin _$ProductImage {

 String get url; String? get thumbnailUrl;
/// Create a copy of ProductImage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductImageCopyWith<ProductImage> get copyWith => _$ProductImageCopyWithImpl<ProductImage>(this as ProductImage, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductImage&&(identical(other.url, url) || other.url == url)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl));
}


@override
int get hashCode => Object.hash(runtimeType,url,thumbnailUrl);

@override
String toString() {
  return 'ProductImage(url: $url, thumbnailUrl: $thumbnailUrl)';
}


}

/// @nodoc
abstract mixin class $ProductImageCopyWith<$Res>  {
  factory $ProductImageCopyWith(ProductImage value, $Res Function(ProductImage) _then) = _$ProductImageCopyWithImpl;
@useResult
$Res call({
 String url, String? thumbnailUrl
});




}
/// @nodoc
class _$ProductImageCopyWithImpl<$Res>
    implements $ProductImageCopyWith<$Res> {
  _$ProductImageCopyWithImpl(this._self, this._then);

  final ProductImage _self;
  final $Res Function(ProductImage) _then;

/// Create a copy of ProductImage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? thumbnailUrl = freezed,}) {
  return _then(_self.copyWith(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductImage].
extension ProductImagePatterns on ProductImage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductImage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductImage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductImage value)  $default,){
final _that = this;
switch (_that) {
case _ProductImage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductImage value)?  $default,){
final _that = this;
switch (_that) {
case _ProductImage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String url,  String? thumbnailUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductImage() when $default != null:
return $default(_that.url,_that.thumbnailUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String url,  String? thumbnailUrl)  $default,) {final _that = this;
switch (_that) {
case _ProductImage():
return $default(_that.url,_that.thumbnailUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String url,  String? thumbnailUrl)?  $default,) {final _that = this;
switch (_that) {
case _ProductImage() when $default != null:
return $default(_that.url,_that.thumbnailUrl);case _:
  return null;

}
}

}

/// @nodoc


class _ProductImage implements ProductImage {
  const _ProductImage({required this.url, this.thumbnailUrl});
  

@override final  String url;
@override final  String? thumbnailUrl;

/// Create a copy of ProductImage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductImageCopyWith<_ProductImage> get copyWith => __$ProductImageCopyWithImpl<_ProductImage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductImage&&(identical(other.url, url) || other.url == url)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl));
}


@override
int get hashCode => Object.hash(runtimeType,url,thumbnailUrl);

@override
String toString() {
  return 'ProductImage(url: $url, thumbnailUrl: $thumbnailUrl)';
}


}

/// @nodoc
abstract mixin class _$ProductImageCopyWith<$Res> implements $ProductImageCopyWith<$Res> {
  factory _$ProductImageCopyWith(_ProductImage value, $Res Function(_ProductImage) _then) = __$ProductImageCopyWithImpl;
@override @useResult
$Res call({
 String url, String? thumbnailUrl
});




}
/// @nodoc
class __$ProductImageCopyWithImpl<$Res>
    implements _$ProductImageCopyWith<$Res> {
  __$ProductImageCopyWithImpl(this._self, this._then);

  final _ProductImage _self;
  final $Res Function(_ProductImage) _then;

/// Create a copy of ProductImage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? thumbnailUrl = freezed,}) {
  return _then(_ProductImage(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ProductAttribute {

 String get name; String get value;
/// Create a copy of ProductAttribute
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductAttributeCopyWith<ProductAttribute> get copyWith => _$ProductAttributeCopyWithImpl<ProductAttribute>(this as ProductAttribute, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductAttribute&&(identical(other.name, name) || other.name == name)&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode => Object.hash(runtimeType,name,value);

@override
String toString() {
  return 'ProductAttribute(name: $name, value: $value)';
}


}

/// @nodoc
abstract mixin class $ProductAttributeCopyWith<$Res>  {
  factory $ProductAttributeCopyWith(ProductAttribute value, $Res Function(ProductAttribute) _then) = _$ProductAttributeCopyWithImpl;
@useResult
$Res call({
 String name, String value
});




}
/// @nodoc
class _$ProductAttributeCopyWithImpl<$Res>
    implements $ProductAttributeCopyWith<$Res> {
  _$ProductAttributeCopyWithImpl(this._self, this._then);

  final ProductAttribute _self;
  final $Res Function(ProductAttribute) _then;

/// Create a copy of ProductAttribute
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? value = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductAttribute].
extension ProductAttributePatterns on ProductAttribute {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductAttribute value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductAttribute() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductAttribute value)  $default,){
final _that = this;
switch (_that) {
case _ProductAttribute():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductAttribute value)?  $default,){
final _that = this;
switch (_that) {
case _ProductAttribute() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String value)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductAttribute() when $default != null:
return $default(_that.name,_that.value);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String value)  $default,) {final _that = this;
switch (_that) {
case _ProductAttribute():
return $default(_that.name,_that.value);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String value)?  $default,) {final _that = this;
switch (_that) {
case _ProductAttribute() when $default != null:
return $default(_that.name,_that.value);case _:
  return null;

}
}

}

/// @nodoc


class _ProductAttribute implements ProductAttribute {
  const _ProductAttribute({required this.name, required this.value});
  

@override final  String name;
@override final  String value;

/// Create a copy of ProductAttribute
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductAttributeCopyWith<_ProductAttribute> get copyWith => __$ProductAttributeCopyWithImpl<_ProductAttribute>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductAttribute&&(identical(other.name, name) || other.name == name)&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode => Object.hash(runtimeType,name,value);

@override
String toString() {
  return 'ProductAttribute(name: $name, value: $value)';
}


}

/// @nodoc
abstract mixin class _$ProductAttributeCopyWith<$Res> implements $ProductAttributeCopyWith<$Res> {
  factory _$ProductAttributeCopyWith(_ProductAttribute value, $Res Function(_ProductAttribute) _then) = __$ProductAttributeCopyWithImpl;
@override @useResult
$Res call({
 String name, String value
});




}
/// @nodoc
class __$ProductAttributeCopyWithImpl<$Res>
    implements _$ProductAttributeCopyWith<$Res> {
  __$ProductAttributeCopyWithImpl(this._self, this._then);

  final _ProductAttribute _self;
  final $Res Function(_ProductAttribute) _then;

/// Create a copy of ProductAttribute
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? value = null,}) {
  return _then(_ProductAttribute(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ColorOption {

 String get name; String get hex;
/// Create a copy of ColorOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ColorOptionCopyWith<ColorOption> get copyWith => _$ColorOptionCopyWithImpl<ColorOption>(this as ColorOption, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ColorOption&&(identical(other.name, name) || other.name == name)&&(identical(other.hex, hex) || other.hex == hex));
}


@override
int get hashCode => Object.hash(runtimeType,name,hex);

@override
String toString() {
  return 'ColorOption(name: $name, hex: $hex)';
}


}

/// @nodoc
abstract mixin class $ColorOptionCopyWith<$Res>  {
  factory $ColorOptionCopyWith(ColorOption value, $Res Function(ColorOption) _then) = _$ColorOptionCopyWithImpl;
@useResult
$Res call({
 String name, String hex
});




}
/// @nodoc
class _$ColorOptionCopyWithImpl<$Res>
    implements $ColorOptionCopyWith<$Res> {
  _$ColorOptionCopyWithImpl(this._self, this._then);

  final ColorOption _self;
  final $Res Function(ColorOption) _then;

/// Create a copy of ColorOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? hex = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,hex: null == hex ? _self.hex : hex // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ColorOption].
extension ColorOptionPatterns on ColorOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ColorOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ColorOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ColorOption value)  $default,){
final _that = this;
switch (_that) {
case _ColorOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ColorOption value)?  $default,){
final _that = this;
switch (_that) {
case _ColorOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String hex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ColorOption() when $default != null:
return $default(_that.name,_that.hex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String hex)  $default,) {final _that = this;
switch (_that) {
case _ColorOption():
return $default(_that.name,_that.hex);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String hex)?  $default,) {final _that = this;
switch (_that) {
case _ColorOption() when $default != null:
return $default(_that.name,_that.hex);case _:
  return null;

}
}

}

/// @nodoc


class _ColorOption implements ColorOption {
  const _ColorOption({required this.name, required this.hex});
  

@override final  String name;
@override final  String hex;

/// Create a copy of ColorOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ColorOptionCopyWith<_ColorOption> get copyWith => __$ColorOptionCopyWithImpl<_ColorOption>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ColorOption&&(identical(other.name, name) || other.name == name)&&(identical(other.hex, hex) || other.hex == hex));
}


@override
int get hashCode => Object.hash(runtimeType,name,hex);

@override
String toString() {
  return 'ColorOption(name: $name, hex: $hex)';
}


}

/// @nodoc
abstract mixin class _$ColorOptionCopyWith<$Res> implements $ColorOptionCopyWith<$Res> {
  factory _$ColorOptionCopyWith(_ColorOption value, $Res Function(_ColorOption) _then) = __$ColorOptionCopyWithImpl;
@override @useResult
$Res call({
 String name, String hex
});




}
/// @nodoc
class __$ColorOptionCopyWithImpl<$Res>
    implements _$ColorOptionCopyWith<$Res> {
  __$ColorOptionCopyWithImpl(this._self, this._then);

  final _ColorOption _self;
  final $Res Function(_ColorOption) _then;

/// Create a copy of ColorOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? hex = null,}) {
  return _then(_ColorOption(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,hex: null == hex ? _self.hex : hex // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ProductVariant {

 int get id; String? get size; String? get color; String get sku; double get effectivePrice; int get stock;
/// Create a copy of ProductVariant
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductVariantCopyWith<ProductVariant> get copyWith => _$ProductVariantCopyWithImpl<ProductVariant>(this as ProductVariant, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductVariant&&(identical(other.id, id) || other.id == id)&&(identical(other.size, size) || other.size == size)&&(identical(other.color, color) || other.color == color)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.effectivePrice, effectivePrice) || other.effectivePrice == effectivePrice)&&(identical(other.stock, stock) || other.stock == stock));
}


@override
int get hashCode => Object.hash(runtimeType,id,size,color,sku,effectivePrice,stock);

@override
String toString() {
  return 'ProductVariant(id: $id, size: $size, color: $color, sku: $sku, effectivePrice: $effectivePrice, stock: $stock)';
}


}

/// @nodoc
abstract mixin class $ProductVariantCopyWith<$Res>  {
  factory $ProductVariantCopyWith(ProductVariant value, $Res Function(ProductVariant) _then) = _$ProductVariantCopyWithImpl;
@useResult
$Res call({
 int id, String? size, String? color, String sku, double effectivePrice, int stock
});




}
/// @nodoc
class _$ProductVariantCopyWithImpl<$Res>
    implements $ProductVariantCopyWith<$Res> {
  _$ProductVariantCopyWithImpl(this._self, this._then);

  final ProductVariant _self;
  final $Res Function(ProductVariant) _then;

/// Create a copy of ProductVariant
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? size = freezed,Object? color = freezed,Object? sku = null,Object? effectivePrice = null,Object? stock = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,effectivePrice: null == effectivePrice ? _self.effectivePrice : effectivePrice // ignore: cast_nullable_to_non_nullable
as double,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductVariant].
extension ProductVariantPatterns on ProductVariant {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductVariant value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductVariant() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductVariant value)  $default,){
final _that = this;
switch (_that) {
case _ProductVariant():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductVariant value)?  $default,){
final _that = this;
switch (_that) {
case _ProductVariant() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String? size,  String? color,  String sku,  double effectivePrice,  int stock)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductVariant() when $default != null:
return $default(_that.id,_that.size,_that.color,_that.sku,_that.effectivePrice,_that.stock);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String? size,  String? color,  String sku,  double effectivePrice,  int stock)  $default,) {final _that = this;
switch (_that) {
case _ProductVariant():
return $default(_that.id,_that.size,_that.color,_that.sku,_that.effectivePrice,_that.stock);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String? size,  String? color,  String sku,  double effectivePrice,  int stock)?  $default,) {final _that = this;
switch (_that) {
case _ProductVariant() when $default != null:
return $default(_that.id,_that.size,_that.color,_that.sku,_that.effectivePrice,_that.stock);case _:
  return null;

}
}

}

/// @nodoc


class _ProductVariant implements ProductVariant {
  const _ProductVariant({required this.id, this.size, this.color, this.sku = '', required this.effectivePrice, this.stock = 0});
  

@override final  int id;
@override final  String? size;
@override final  String? color;
@override@JsonKey() final  String sku;
@override final  double effectivePrice;
@override@JsonKey() final  int stock;

/// Create a copy of ProductVariant
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductVariantCopyWith<_ProductVariant> get copyWith => __$ProductVariantCopyWithImpl<_ProductVariant>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductVariant&&(identical(other.id, id) || other.id == id)&&(identical(other.size, size) || other.size == size)&&(identical(other.color, color) || other.color == color)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.effectivePrice, effectivePrice) || other.effectivePrice == effectivePrice)&&(identical(other.stock, stock) || other.stock == stock));
}


@override
int get hashCode => Object.hash(runtimeType,id,size,color,sku,effectivePrice,stock);

@override
String toString() {
  return 'ProductVariant(id: $id, size: $size, color: $color, sku: $sku, effectivePrice: $effectivePrice, stock: $stock)';
}


}

/// @nodoc
abstract mixin class _$ProductVariantCopyWith<$Res> implements $ProductVariantCopyWith<$Res> {
  factory _$ProductVariantCopyWith(_ProductVariant value, $Res Function(_ProductVariant) _then) = __$ProductVariantCopyWithImpl;
@override @useResult
$Res call({
 int id, String? size, String? color, String sku, double effectivePrice, int stock
});




}
/// @nodoc
class __$ProductVariantCopyWithImpl<$Res>
    implements _$ProductVariantCopyWith<$Res> {
  __$ProductVariantCopyWithImpl(this._self, this._then);

  final _ProductVariant _self;
  final $Res Function(_ProductVariant) _then;

/// Create a copy of ProductVariant
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? size = freezed,Object? color = freezed,Object? sku = null,Object? effectivePrice = null,Object? stock = null,}) {
  return _then(_ProductVariant(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,effectivePrice: null == effectivePrice ? _self.effectivePrice : effectivePrice // ignore: cast_nullable_to_non_nullable
as double,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$ProductDetail {

 Product get summary; String get description; String get sku; int get stock; bool get allowBackorder; int? get backorderLeadTime; String? get videoUrl; String get fit; String get season; List<ProductImage> get images; List<ProductAttribute> get attributes; List<ProductVariant> get variants; List<String> get sizes; List<ColorOption> get colors; List<Product> get similar;
/// Create a copy of ProductDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductDetailCopyWith<ProductDetail> get copyWith => _$ProductDetailCopyWithImpl<ProductDetail>(this as ProductDetail, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductDetail&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.description, description) || other.description == description)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.stock, stock) || other.stock == stock)&&(identical(other.allowBackorder, allowBackorder) || other.allowBackorder == allowBackorder)&&(identical(other.backorderLeadTime, backorderLeadTime) || other.backorderLeadTime == backorderLeadTime)&&(identical(other.videoUrl, videoUrl) || other.videoUrl == videoUrl)&&(identical(other.fit, fit) || other.fit == fit)&&(identical(other.season, season) || other.season == season)&&const DeepCollectionEquality().equals(other.images, images)&&const DeepCollectionEquality().equals(other.attributes, attributes)&&const DeepCollectionEquality().equals(other.variants, variants)&&const DeepCollectionEquality().equals(other.sizes, sizes)&&const DeepCollectionEquality().equals(other.colors, colors)&&const DeepCollectionEquality().equals(other.similar, similar));
}


@override
int get hashCode => Object.hash(runtimeType,summary,description,sku,stock,allowBackorder,backorderLeadTime,videoUrl,fit,season,const DeepCollectionEquality().hash(images),const DeepCollectionEquality().hash(attributes),const DeepCollectionEquality().hash(variants),const DeepCollectionEquality().hash(sizes),const DeepCollectionEquality().hash(colors),const DeepCollectionEquality().hash(similar));

@override
String toString() {
  return 'ProductDetail(summary: $summary, description: $description, sku: $sku, stock: $stock, allowBackorder: $allowBackorder, backorderLeadTime: $backorderLeadTime, videoUrl: $videoUrl, fit: $fit, season: $season, images: $images, attributes: $attributes, variants: $variants, sizes: $sizes, colors: $colors, similar: $similar)';
}


}

/// @nodoc
abstract mixin class $ProductDetailCopyWith<$Res>  {
  factory $ProductDetailCopyWith(ProductDetail value, $Res Function(ProductDetail) _then) = _$ProductDetailCopyWithImpl;
@useResult
$Res call({
 Product summary, String description, String sku, int stock, bool allowBackorder, int? backorderLeadTime, String? videoUrl, String fit, String season, List<ProductImage> images, List<ProductAttribute> attributes, List<ProductVariant> variants, List<String> sizes, List<ColorOption> colors, List<Product> similar
});


$ProductCopyWith<$Res> get summary;

}
/// @nodoc
class _$ProductDetailCopyWithImpl<$Res>
    implements $ProductDetailCopyWith<$Res> {
  _$ProductDetailCopyWithImpl(this._self, this._then);

  final ProductDetail _self;
  final $Res Function(ProductDetail) _then;

/// Create a copy of ProductDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? summary = null,Object? description = null,Object? sku = null,Object? stock = null,Object? allowBackorder = null,Object? backorderLeadTime = freezed,Object? videoUrl = freezed,Object? fit = null,Object? season = null,Object? images = null,Object? attributes = null,Object? variants = null,Object? sizes = null,Object? colors = null,Object? similar = null,}) {
  return _then(_self.copyWith(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as Product,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,allowBackorder: null == allowBackorder ? _self.allowBackorder : allowBackorder // ignore: cast_nullable_to_non_nullable
as bool,backorderLeadTime: freezed == backorderLeadTime ? _self.backorderLeadTime : backorderLeadTime // ignore: cast_nullable_to_non_nullable
as int?,videoUrl: freezed == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String?,fit: null == fit ? _self.fit : fit // ignore: cast_nullable_to_non_nullable
as String,season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as String,images: null == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<ProductImage>,attributes: null == attributes ? _self.attributes : attributes // ignore: cast_nullable_to_non_nullable
as List<ProductAttribute>,variants: null == variants ? _self.variants : variants // ignore: cast_nullable_to_non_nullable
as List<ProductVariant>,sizes: null == sizes ? _self.sizes : sizes // ignore: cast_nullable_to_non_nullable
as List<String>,colors: null == colors ? _self.colors : colors // ignore: cast_nullable_to_non_nullable
as List<ColorOption>,similar: null == similar ? _self.similar : similar // ignore: cast_nullable_to_non_nullable
as List<Product>,
  ));
}
/// Create a copy of ProductDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductCopyWith<$Res> get summary {
  
  return $ProductCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProductDetail].
extension ProductDetailPatterns on ProductDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductDetail value)  $default,){
final _that = this;
switch (_that) {
case _ProductDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductDetail value)?  $default,){
final _that = this;
switch (_that) {
case _ProductDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Product summary,  String description,  String sku,  int stock,  bool allowBackorder,  int? backorderLeadTime,  String? videoUrl,  String fit,  String season,  List<ProductImage> images,  List<ProductAttribute> attributes,  List<ProductVariant> variants,  List<String> sizes,  List<ColorOption> colors,  List<Product> similar)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductDetail() when $default != null:
return $default(_that.summary,_that.description,_that.sku,_that.stock,_that.allowBackorder,_that.backorderLeadTime,_that.videoUrl,_that.fit,_that.season,_that.images,_that.attributes,_that.variants,_that.sizes,_that.colors,_that.similar);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Product summary,  String description,  String sku,  int stock,  bool allowBackorder,  int? backorderLeadTime,  String? videoUrl,  String fit,  String season,  List<ProductImage> images,  List<ProductAttribute> attributes,  List<ProductVariant> variants,  List<String> sizes,  List<ColorOption> colors,  List<Product> similar)  $default,) {final _that = this;
switch (_that) {
case _ProductDetail():
return $default(_that.summary,_that.description,_that.sku,_that.stock,_that.allowBackorder,_that.backorderLeadTime,_that.videoUrl,_that.fit,_that.season,_that.images,_that.attributes,_that.variants,_that.sizes,_that.colors,_that.similar);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Product summary,  String description,  String sku,  int stock,  bool allowBackorder,  int? backorderLeadTime,  String? videoUrl,  String fit,  String season,  List<ProductImage> images,  List<ProductAttribute> attributes,  List<ProductVariant> variants,  List<String> sizes,  List<ColorOption> colors,  List<Product> similar)?  $default,) {final _that = this;
switch (_that) {
case _ProductDetail() when $default != null:
return $default(_that.summary,_that.description,_that.sku,_that.stock,_that.allowBackorder,_that.backorderLeadTime,_that.videoUrl,_that.fit,_that.season,_that.images,_that.attributes,_that.variants,_that.sizes,_that.colors,_that.similar);case _:
  return null;

}
}

}

/// @nodoc


class _ProductDetail extends ProductDetail {
  const _ProductDetail({required this.summary, this.description = '', this.sku = '', this.stock = 0, this.allowBackorder = false, this.backorderLeadTime, this.videoUrl, this.fit = '', this.season = '', final  List<ProductImage> images = const <ProductImage>[], final  List<ProductAttribute> attributes = const <ProductAttribute>[], final  List<ProductVariant> variants = const <ProductVariant>[], final  List<String> sizes = const <String>[], final  List<ColorOption> colors = const <ColorOption>[], final  List<Product> similar = const <Product>[]}): _images = images,_attributes = attributes,_variants = variants,_sizes = sizes,_colors = colors,_similar = similar,super._();
  

@override final  Product summary;
@override@JsonKey() final  String description;
@override@JsonKey() final  String sku;
@override@JsonKey() final  int stock;
@override@JsonKey() final  bool allowBackorder;
@override final  int? backorderLeadTime;
@override final  String? videoUrl;
@override@JsonKey() final  String fit;
@override@JsonKey() final  String season;
 final  List<ProductImage> _images;
@override@JsonKey() List<ProductImage> get images {
  if (_images is EqualUnmodifiableListView) return _images;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_images);
}

 final  List<ProductAttribute> _attributes;
@override@JsonKey() List<ProductAttribute> get attributes {
  if (_attributes is EqualUnmodifiableListView) return _attributes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attributes);
}

 final  List<ProductVariant> _variants;
@override@JsonKey() List<ProductVariant> get variants {
  if (_variants is EqualUnmodifiableListView) return _variants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_variants);
}

 final  List<String> _sizes;
@override@JsonKey() List<String> get sizes {
  if (_sizes is EqualUnmodifiableListView) return _sizes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sizes);
}

 final  List<ColorOption> _colors;
@override@JsonKey() List<ColorOption> get colors {
  if (_colors is EqualUnmodifiableListView) return _colors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_colors);
}

 final  List<Product> _similar;
@override@JsonKey() List<Product> get similar {
  if (_similar is EqualUnmodifiableListView) return _similar;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_similar);
}


/// Create a copy of ProductDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductDetailCopyWith<_ProductDetail> get copyWith => __$ProductDetailCopyWithImpl<_ProductDetail>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductDetail&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.description, description) || other.description == description)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.stock, stock) || other.stock == stock)&&(identical(other.allowBackorder, allowBackorder) || other.allowBackorder == allowBackorder)&&(identical(other.backorderLeadTime, backorderLeadTime) || other.backorderLeadTime == backorderLeadTime)&&(identical(other.videoUrl, videoUrl) || other.videoUrl == videoUrl)&&(identical(other.fit, fit) || other.fit == fit)&&(identical(other.season, season) || other.season == season)&&const DeepCollectionEquality().equals(other._images, _images)&&const DeepCollectionEquality().equals(other._attributes, _attributes)&&const DeepCollectionEquality().equals(other._variants, _variants)&&const DeepCollectionEquality().equals(other._sizes, _sizes)&&const DeepCollectionEquality().equals(other._colors, _colors)&&const DeepCollectionEquality().equals(other._similar, _similar));
}


@override
int get hashCode => Object.hash(runtimeType,summary,description,sku,stock,allowBackorder,backorderLeadTime,videoUrl,fit,season,const DeepCollectionEquality().hash(_images),const DeepCollectionEquality().hash(_attributes),const DeepCollectionEquality().hash(_variants),const DeepCollectionEquality().hash(_sizes),const DeepCollectionEquality().hash(_colors),const DeepCollectionEquality().hash(_similar));

@override
String toString() {
  return 'ProductDetail(summary: $summary, description: $description, sku: $sku, stock: $stock, allowBackorder: $allowBackorder, backorderLeadTime: $backorderLeadTime, videoUrl: $videoUrl, fit: $fit, season: $season, images: $images, attributes: $attributes, variants: $variants, sizes: $sizes, colors: $colors, similar: $similar)';
}


}

/// @nodoc
abstract mixin class _$ProductDetailCopyWith<$Res> implements $ProductDetailCopyWith<$Res> {
  factory _$ProductDetailCopyWith(_ProductDetail value, $Res Function(_ProductDetail) _then) = __$ProductDetailCopyWithImpl;
@override @useResult
$Res call({
 Product summary, String description, String sku, int stock, bool allowBackorder, int? backorderLeadTime, String? videoUrl, String fit, String season, List<ProductImage> images, List<ProductAttribute> attributes, List<ProductVariant> variants, List<String> sizes, List<ColorOption> colors, List<Product> similar
});


@override $ProductCopyWith<$Res> get summary;

}
/// @nodoc
class __$ProductDetailCopyWithImpl<$Res>
    implements _$ProductDetailCopyWith<$Res> {
  __$ProductDetailCopyWithImpl(this._self, this._then);

  final _ProductDetail _self;
  final $Res Function(_ProductDetail) _then;

/// Create a copy of ProductDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? summary = null,Object? description = null,Object? sku = null,Object? stock = null,Object? allowBackorder = null,Object? backorderLeadTime = freezed,Object? videoUrl = freezed,Object? fit = null,Object? season = null,Object? images = null,Object? attributes = null,Object? variants = null,Object? sizes = null,Object? colors = null,Object? similar = null,}) {
  return _then(_ProductDetail(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as Product,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,allowBackorder: null == allowBackorder ? _self.allowBackorder : allowBackorder // ignore: cast_nullable_to_non_nullable
as bool,backorderLeadTime: freezed == backorderLeadTime ? _self.backorderLeadTime : backorderLeadTime // ignore: cast_nullable_to_non_nullable
as int?,videoUrl: freezed == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String?,fit: null == fit ? _self.fit : fit // ignore: cast_nullable_to_non_nullable
as String,season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as String,images: null == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<ProductImage>,attributes: null == attributes ? _self._attributes : attributes // ignore: cast_nullable_to_non_nullable
as List<ProductAttribute>,variants: null == variants ? _self._variants : variants // ignore: cast_nullable_to_non_nullable
as List<ProductVariant>,sizes: null == sizes ? _self._sizes : sizes // ignore: cast_nullable_to_non_nullable
as List<String>,colors: null == colors ? _self._colors : colors // ignore: cast_nullable_to_non_nullable
as List<ColorOption>,similar: null == similar ? _self._similar : similar // ignore: cast_nullable_to_non_nullable
as List<Product>,
  ));
}

/// Create a copy of ProductDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductCopyWith<$Res> get summary {
  
  return $ProductCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

/// @nodoc
mixin _$HomeTab {

 String get slug; String get name;
/// Create a copy of HomeTab
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeTabCopyWith<HomeTab> get copyWith => _$HomeTabCopyWithImpl<HomeTab>(this as HomeTab, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeTab&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode => Object.hash(runtimeType,slug,name);

@override
String toString() {
  return 'HomeTab(slug: $slug, name: $name)';
}


}

/// @nodoc
abstract mixin class $HomeTabCopyWith<$Res>  {
  factory $HomeTabCopyWith(HomeTab value, $Res Function(HomeTab) _then) = _$HomeTabCopyWithImpl;
@useResult
$Res call({
 String slug, String name
});




}
/// @nodoc
class _$HomeTabCopyWithImpl<$Res>
    implements $HomeTabCopyWith<$Res> {
  _$HomeTabCopyWithImpl(this._self, this._then);

  final HomeTab _self;
  final $Res Function(HomeTab) _then;

/// Create a copy of HomeTab
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? slug = null,Object? name = null,}) {
  return _then(_self.copyWith(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeTab].
extension HomeTabPatterns on HomeTab {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeTab value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeTab() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeTab value)  $default,){
final _that = this;
switch (_that) {
case _HomeTab():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeTab value)?  $default,){
final _that = this;
switch (_that) {
case _HomeTab() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String slug,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeTab() when $default != null:
return $default(_that.slug,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String slug,  String name)  $default,) {final _that = this;
switch (_that) {
case _HomeTab():
return $default(_that.slug,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String slug,  String name)?  $default,) {final _that = this;
switch (_that) {
case _HomeTab() when $default != null:
return $default(_that.slug,_that.name);case _:
  return null;

}
}

}

/// @nodoc


class _HomeTab implements HomeTab {
  const _HomeTab({required this.slug, required this.name});
  

@override final  String slug;
@override final  String name;

/// Create a copy of HomeTab
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeTabCopyWith<_HomeTab> get copyWith => __$HomeTabCopyWithImpl<_HomeTab>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeTab&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode => Object.hash(runtimeType,slug,name);

@override
String toString() {
  return 'HomeTab(slug: $slug, name: $name)';
}


}

/// @nodoc
abstract mixin class _$HomeTabCopyWith<$Res> implements $HomeTabCopyWith<$Res> {
  factory _$HomeTabCopyWith(_HomeTab value, $Res Function(_HomeTab) _then) = __$HomeTabCopyWithImpl;
@override @useResult
$Res call({
 String slug, String name
});




}
/// @nodoc
class __$HomeTabCopyWithImpl<$Res>
    implements _$HomeTabCopyWith<$Res> {
  __$HomeTabCopyWithImpl(this._self, this._then);

  final _HomeTab _self;
  final $Res Function(_HomeTab) _then;

/// Create a copy of HomeTab
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? slug = null,Object? name = null,}) {
  return _then(_HomeTab(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$HomeBanner {

 int get id; String get title; String get subtitle; String? get imageUrl; String get link;
/// Create a copy of HomeBanner
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeBannerCopyWith<HomeBanner> get copyWith => _$HomeBannerCopyWithImpl<HomeBanner>(this as HomeBanner, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeBanner&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.link, link) || other.link == link));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,subtitle,imageUrl,link);

@override
String toString() {
  return 'HomeBanner(id: $id, title: $title, subtitle: $subtitle, imageUrl: $imageUrl, link: $link)';
}


}

/// @nodoc
abstract mixin class $HomeBannerCopyWith<$Res>  {
  factory $HomeBannerCopyWith(HomeBanner value, $Res Function(HomeBanner) _then) = _$HomeBannerCopyWithImpl;
@useResult
$Res call({
 int id, String title, String subtitle, String? imageUrl, String link
});




}
/// @nodoc
class _$HomeBannerCopyWithImpl<$Res>
    implements $HomeBannerCopyWith<$Res> {
  _$HomeBannerCopyWithImpl(this._self, this._then);

  final HomeBanner _self;
  final $Res Function(HomeBanner) _then;

/// Create a copy of HomeBanner
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? subtitle = null,Object? imageUrl = freezed,Object? link = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,link: null == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeBanner].
extension HomeBannerPatterns on HomeBanner {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeBanner value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeBanner() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeBanner value)  $default,){
final _that = this;
switch (_that) {
case _HomeBanner():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeBanner value)?  $default,){
final _that = this;
switch (_that) {
case _HomeBanner() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String title,  String subtitle,  String? imageUrl,  String link)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeBanner() when $default != null:
return $default(_that.id,_that.title,_that.subtitle,_that.imageUrl,_that.link);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String title,  String subtitle,  String? imageUrl,  String link)  $default,) {final _that = this;
switch (_that) {
case _HomeBanner():
return $default(_that.id,_that.title,_that.subtitle,_that.imageUrl,_that.link);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String title,  String subtitle,  String? imageUrl,  String link)?  $default,) {final _that = this;
switch (_that) {
case _HomeBanner() when $default != null:
return $default(_that.id,_that.title,_that.subtitle,_that.imageUrl,_that.link);case _:
  return null;

}
}

}

/// @nodoc


class _HomeBanner implements HomeBanner {
  const _HomeBanner({required this.id, this.title = '', this.subtitle = '', this.imageUrl, this.link = ''});
  

@override final  int id;
@override@JsonKey() final  String title;
@override@JsonKey() final  String subtitle;
@override final  String? imageUrl;
@override@JsonKey() final  String link;

/// Create a copy of HomeBanner
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeBannerCopyWith<_HomeBanner> get copyWith => __$HomeBannerCopyWithImpl<_HomeBanner>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeBanner&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.link, link) || other.link == link));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,subtitle,imageUrl,link);

@override
String toString() {
  return 'HomeBanner(id: $id, title: $title, subtitle: $subtitle, imageUrl: $imageUrl, link: $link)';
}


}

/// @nodoc
abstract mixin class _$HomeBannerCopyWith<$Res> implements $HomeBannerCopyWith<$Res> {
  factory _$HomeBannerCopyWith(_HomeBanner value, $Res Function(_HomeBanner) _then) = __$HomeBannerCopyWithImpl;
@override @useResult
$Res call({
 int id, String title, String subtitle, String? imageUrl, String link
});




}
/// @nodoc
class __$HomeBannerCopyWithImpl<$Res>
    implements _$HomeBannerCopyWith<$Res> {
  __$HomeBannerCopyWithImpl(this._self, this._then);

  final _HomeBanner _self;
  final $Res Function(_HomeBanner) _then;

/// Create a copy of HomeBanner
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? subtitle = null,Object? imageUrl = freezed,Object? link = null,}) {
  return _then(_HomeBanner(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,link: null == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$PromoStrip {

 String get text; String get link;
/// Create a copy of PromoStrip
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PromoStripCopyWith<PromoStrip> get copyWith => _$PromoStripCopyWithImpl<PromoStrip>(this as PromoStrip, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PromoStrip&&(identical(other.text, text) || other.text == text)&&(identical(other.link, link) || other.link == link));
}


@override
int get hashCode => Object.hash(runtimeType,text,link);

@override
String toString() {
  return 'PromoStrip(text: $text, link: $link)';
}


}

/// @nodoc
abstract mixin class $PromoStripCopyWith<$Res>  {
  factory $PromoStripCopyWith(PromoStrip value, $Res Function(PromoStrip) _then) = _$PromoStripCopyWithImpl;
@useResult
$Res call({
 String text, String link
});




}
/// @nodoc
class _$PromoStripCopyWithImpl<$Res>
    implements $PromoStripCopyWith<$Res> {
  _$PromoStripCopyWithImpl(this._self, this._then);

  final PromoStrip _self;
  final $Res Function(PromoStrip) _then;

/// Create a copy of PromoStrip
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? link = null,}) {
  return _then(_self.copyWith(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,link: null == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PromoStrip].
extension PromoStripPatterns on PromoStrip {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PromoStrip value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PromoStrip() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PromoStrip value)  $default,){
final _that = this;
switch (_that) {
case _PromoStrip():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PromoStrip value)?  $default,){
final _that = this;
switch (_that) {
case _PromoStrip() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String text,  String link)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PromoStrip() when $default != null:
return $default(_that.text,_that.link);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String text,  String link)  $default,) {final _that = this;
switch (_that) {
case _PromoStrip():
return $default(_that.text,_that.link);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String text,  String link)?  $default,) {final _that = this;
switch (_that) {
case _PromoStrip() when $default != null:
return $default(_that.text,_that.link);case _:
  return null;

}
}

}

/// @nodoc


class _PromoStrip implements PromoStrip {
  const _PromoStrip({required this.text, this.link = ''});
  

@override final  String text;
@override@JsonKey() final  String link;

/// Create a copy of PromoStrip
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PromoStripCopyWith<_PromoStrip> get copyWith => __$PromoStripCopyWithImpl<_PromoStrip>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PromoStrip&&(identical(other.text, text) || other.text == text)&&(identical(other.link, link) || other.link == link));
}


@override
int get hashCode => Object.hash(runtimeType,text,link);

@override
String toString() {
  return 'PromoStrip(text: $text, link: $link)';
}


}

/// @nodoc
abstract mixin class _$PromoStripCopyWith<$Res> implements $PromoStripCopyWith<$Res> {
  factory _$PromoStripCopyWith(_PromoStrip value, $Res Function(_PromoStrip) _then) = __$PromoStripCopyWithImpl;
@override @useResult
$Res call({
 String text, String link
});




}
/// @nodoc
class __$PromoStripCopyWithImpl<$Res>
    implements _$PromoStripCopyWith<$Res> {
  __$PromoStripCopyWithImpl(this._self, this._then);

  final _PromoStrip _self;
  final $Res Function(_PromoStrip) _then;

/// Create a copy of PromoStrip
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? link = null,}) {
  return _then(_PromoStrip(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,link: null == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$HomeFeed {

 List<HomeTab> get tabs; List<HomeBanner> get banners; PromoStrip? get promoStrip; List<Category> get categories; List<Product> get newProducts; List<Product> get dailyDeals; List<Product> get bestSellers;/// « Pour vos enfants » (Module 14) : sélection d'après les enfants et
/// centres d'intérêt du parent connecté ; vide pour un invité.
 List<Product> get forYou;
/// Create a copy of HomeFeed
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeFeedCopyWith<HomeFeed> get copyWith => _$HomeFeedCopyWithImpl<HomeFeed>(this as HomeFeed, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeFeed&&const DeepCollectionEquality().equals(other.tabs, tabs)&&const DeepCollectionEquality().equals(other.banners, banners)&&(identical(other.promoStrip, promoStrip) || other.promoStrip == promoStrip)&&const DeepCollectionEquality().equals(other.categories, categories)&&const DeepCollectionEquality().equals(other.newProducts, newProducts)&&const DeepCollectionEquality().equals(other.dailyDeals, dailyDeals)&&const DeepCollectionEquality().equals(other.bestSellers, bestSellers)&&const DeepCollectionEquality().equals(other.forYou, forYou));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(tabs),const DeepCollectionEquality().hash(banners),promoStrip,const DeepCollectionEquality().hash(categories),const DeepCollectionEquality().hash(newProducts),const DeepCollectionEquality().hash(dailyDeals),const DeepCollectionEquality().hash(bestSellers),const DeepCollectionEquality().hash(forYou));

@override
String toString() {
  return 'HomeFeed(tabs: $tabs, banners: $banners, promoStrip: $promoStrip, categories: $categories, newProducts: $newProducts, dailyDeals: $dailyDeals, bestSellers: $bestSellers, forYou: $forYou)';
}


}

/// @nodoc
abstract mixin class $HomeFeedCopyWith<$Res>  {
  factory $HomeFeedCopyWith(HomeFeed value, $Res Function(HomeFeed) _then) = _$HomeFeedCopyWithImpl;
@useResult
$Res call({
 List<HomeTab> tabs, List<HomeBanner> banners, PromoStrip? promoStrip, List<Category> categories, List<Product> newProducts, List<Product> dailyDeals, List<Product> bestSellers, List<Product> forYou
});


$PromoStripCopyWith<$Res>? get promoStrip;

}
/// @nodoc
class _$HomeFeedCopyWithImpl<$Res>
    implements $HomeFeedCopyWith<$Res> {
  _$HomeFeedCopyWithImpl(this._self, this._then);

  final HomeFeed _self;
  final $Res Function(HomeFeed) _then;

/// Create a copy of HomeFeed
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tabs = null,Object? banners = null,Object? promoStrip = freezed,Object? categories = null,Object? newProducts = null,Object? dailyDeals = null,Object? bestSellers = null,Object? forYou = null,}) {
  return _then(_self.copyWith(
tabs: null == tabs ? _self.tabs : tabs // ignore: cast_nullable_to_non_nullable
as List<HomeTab>,banners: null == banners ? _self.banners : banners // ignore: cast_nullable_to_non_nullable
as List<HomeBanner>,promoStrip: freezed == promoStrip ? _self.promoStrip : promoStrip // ignore: cast_nullable_to_non_nullable
as PromoStrip?,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,newProducts: null == newProducts ? _self.newProducts : newProducts // ignore: cast_nullable_to_non_nullable
as List<Product>,dailyDeals: null == dailyDeals ? _self.dailyDeals : dailyDeals // ignore: cast_nullable_to_non_nullable
as List<Product>,bestSellers: null == bestSellers ? _self.bestSellers : bestSellers // ignore: cast_nullable_to_non_nullable
as List<Product>,forYou: null == forYou ? _self.forYou : forYou // ignore: cast_nullable_to_non_nullable
as List<Product>,
  ));
}
/// Create a copy of HomeFeed
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PromoStripCopyWith<$Res>? get promoStrip {
    if (_self.promoStrip == null) {
    return null;
  }

  return $PromoStripCopyWith<$Res>(_self.promoStrip!, (value) {
    return _then(_self.copyWith(promoStrip: value));
  });
}
}


/// Adds pattern-matching-related methods to [HomeFeed].
extension HomeFeedPatterns on HomeFeed {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeFeed value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeFeed() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeFeed value)  $default,){
final _that = this;
switch (_that) {
case _HomeFeed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeFeed value)?  $default,){
final _that = this;
switch (_that) {
case _HomeFeed() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<HomeTab> tabs,  List<HomeBanner> banners,  PromoStrip? promoStrip,  List<Category> categories,  List<Product> newProducts,  List<Product> dailyDeals,  List<Product> bestSellers,  List<Product> forYou)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeFeed() when $default != null:
return $default(_that.tabs,_that.banners,_that.promoStrip,_that.categories,_that.newProducts,_that.dailyDeals,_that.bestSellers,_that.forYou);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<HomeTab> tabs,  List<HomeBanner> banners,  PromoStrip? promoStrip,  List<Category> categories,  List<Product> newProducts,  List<Product> dailyDeals,  List<Product> bestSellers,  List<Product> forYou)  $default,) {final _that = this;
switch (_that) {
case _HomeFeed():
return $default(_that.tabs,_that.banners,_that.promoStrip,_that.categories,_that.newProducts,_that.dailyDeals,_that.bestSellers,_that.forYou);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<HomeTab> tabs,  List<HomeBanner> banners,  PromoStrip? promoStrip,  List<Category> categories,  List<Product> newProducts,  List<Product> dailyDeals,  List<Product> bestSellers,  List<Product> forYou)?  $default,) {final _that = this;
switch (_that) {
case _HomeFeed() when $default != null:
return $default(_that.tabs,_that.banners,_that.promoStrip,_that.categories,_that.newProducts,_that.dailyDeals,_that.bestSellers,_that.forYou);case _:
  return null;

}
}

}

/// @nodoc


class _HomeFeed implements HomeFeed {
  const _HomeFeed({final  List<HomeTab> tabs = const <HomeTab>[], final  List<HomeBanner> banners = const <HomeBanner>[], this.promoStrip, final  List<Category> categories = const <Category>[], final  List<Product> newProducts = const <Product>[], final  List<Product> dailyDeals = const <Product>[], final  List<Product> bestSellers = const <Product>[], final  List<Product> forYou = const <Product>[]}): _tabs = tabs,_banners = banners,_categories = categories,_newProducts = newProducts,_dailyDeals = dailyDeals,_bestSellers = bestSellers,_forYou = forYou;
  

 final  List<HomeTab> _tabs;
@override@JsonKey() List<HomeTab> get tabs {
  if (_tabs is EqualUnmodifiableListView) return _tabs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tabs);
}

 final  List<HomeBanner> _banners;
@override@JsonKey() List<HomeBanner> get banners {
  if (_banners is EqualUnmodifiableListView) return _banners;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_banners);
}

@override final  PromoStrip? promoStrip;
 final  List<Category> _categories;
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

 final  List<Product> _newProducts;
@override@JsonKey() List<Product> get newProducts {
  if (_newProducts is EqualUnmodifiableListView) return _newProducts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_newProducts);
}

 final  List<Product> _dailyDeals;
@override@JsonKey() List<Product> get dailyDeals {
  if (_dailyDeals is EqualUnmodifiableListView) return _dailyDeals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dailyDeals);
}

 final  List<Product> _bestSellers;
@override@JsonKey() List<Product> get bestSellers {
  if (_bestSellers is EqualUnmodifiableListView) return _bestSellers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bestSellers);
}

/// « Pour vos enfants » (Module 14) : sélection d'après les enfants et
/// centres d'intérêt du parent connecté ; vide pour un invité.
 final  List<Product> _forYou;
/// « Pour vos enfants » (Module 14) : sélection d'après les enfants et
/// centres d'intérêt du parent connecté ; vide pour un invité.
@override@JsonKey() List<Product> get forYou {
  if (_forYou is EqualUnmodifiableListView) return _forYou;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_forYou);
}


/// Create a copy of HomeFeed
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeFeedCopyWith<_HomeFeed> get copyWith => __$HomeFeedCopyWithImpl<_HomeFeed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeFeed&&const DeepCollectionEquality().equals(other._tabs, _tabs)&&const DeepCollectionEquality().equals(other._banners, _banners)&&(identical(other.promoStrip, promoStrip) || other.promoStrip == promoStrip)&&const DeepCollectionEquality().equals(other._categories, _categories)&&const DeepCollectionEquality().equals(other._newProducts, _newProducts)&&const DeepCollectionEquality().equals(other._dailyDeals, _dailyDeals)&&const DeepCollectionEquality().equals(other._bestSellers, _bestSellers)&&const DeepCollectionEquality().equals(other._forYou, _forYou));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_tabs),const DeepCollectionEquality().hash(_banners),promoStrip,const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_newProducts),const DeepCollectionEquality().hash(_dailyDeals),const DeepCollectionEquality().hash(_bestSellers),const DeepCollectionEquality().hash(_forYou));

@override
String toString() {
  return 'HomeFeed(tabs: $tabs, banners: $banners, promoStrip: $promoStrip, categories: $categories, newProducts: $newProducts, dailyDeals: $dailyDeals, bestSellers: $bestSellers, forYou: $forYou)';
}


}

/// @nodoc
abstract mixin class _$HomeFeedCopyWith<$Res> implements $HomeFeedCopyWith<$Res> {
  factory _$HomeFeedCopyWith(_HomeFeed value, $Res Function(_HomeFeed) _then) = __$HomeFeedCopyWithImpl;
@override @useResult
$Res call({
 List<HomeTab> tabs, List<HomeBanner> banners, PromoStrip? promoStrip, List<Category> categories, List<Product> newProducts, List<Product> dailyDeals, List<Product> bestSellers, List<Product> forYou
});


@override $PromoStripCopyWith<$Res>? get promoStrip;

}
/// @nodoc
class __$HomeFeedCopyWithImpl<$Res>
    implements _$HomeFeedCopyWith<$Res> {
  __$HomeFeedCopyWithImpl(this._self, this._then);

  final _HomeFeed _self;
  final $Res Function(_HomeFeed) _then;

/// Create a copy of HomeFeed
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tabs = null,Object? banners = null,Object? promoStrip = freezed,Object? categories = null,Object? newProducts = null,Object? dailyDeals = null,Object? bestSellers = null,Object? forYou = null,}) {
  return _then(_HomeFeed(
tabs: null == tabs ? _self._tabs : tabs // ignore: cast_nullable_to_non_nullable
as List<HomeTab>,banners: null == banners ? _self._banners : banners // ignore: cast_nullable_to_non_nullable
as List<HomeBanner>,promoStrip: freezed == promoStrip ? _self.promoStrip : promoStrip // ignore: cast_nullable_to_non_nullable
as PromoStrip?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,newProducts: null == newProducts ? _self._newProducts : newProducts // ignore: cast_nullable_to_non_nullable
as List<Product>,dailyDeals: null == dailyDeals ? _self._dailyDeals : dailyDeals // ignore: cast_nullable_to_non_nullable
as List<Product>,bestSellers: null == bestSellers ? _self._bestSellers : bestSellers // ignore: cast_nullable_to_non_nullable
as List<Product>,forYou: null == forYou ? _self._forYou : forYou // ignore: cast_nullable_to_non_nullable
as List<Product>,
  ));
}

/// Create a copy of HomeFeed
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PromoStripCopyWith<$Res>? get promoStrip {
    if (_self.promoStrip == null) {
    return null;
  }

  return $PromoStripCopyWith<$Res>(_self.promoStrip!, (value) {
    return _then(_self.copyWith(promoStrip: value));
  });
}
}

/// @nodoc
mixin _$CategoryCatalog {

 List<Category> get roots; PromoStrip? get promoStrip;
/// Create a copy of CategoryCatalog
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryCatalogCopyWith<CategoryCatalog> get copyWith => _$CategoryCatalogCopyWithImpl<CategoryCatalog>(this as CategoryCatalog, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategoryCatalog&&const DeepCollectionEquality().equals(other.roots, roots)&&(identical(other.promoStrip, promoStrip) || other.promoStrip == promoStrip));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(roots),promoStrip);

@override
String toString() {
  return 'CategoryCatalog(roots: $roots, promoStrip: $promoStrip)';
}


}

/// @nodoc
abstract mixin class $CategoryCatalogCopyWith<$Res>  {
  factory $CategoryCatalogCopyWith(CategoryCatalog value, $Res Function(CategoryCatalog) _then) = _$CategoryCatalogCopyWithImpl;
@useResult
$Res call({
 List<Category> roots, PromoStrip? promoStrip
});


$PromoStripCopyWith<$Res>? get promoStrip;

}
/// @nodoc
class _$CategoryCatalogCopyWithImpl<$Res>
    implements $CategoryCatalogCopyWith<$Res> {
  _$CategoryCatalogCopyWithImpl(this._self, this._then);

  final CategoryCatalog _self;
  final $Res Function(CategoryCatalog) _then;

/// Create a copy of CategoryCatalog
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roots = null,Object? promoStrip = freezed,}) {
  return _then(_self.copyWith(
roots: null == roots ? _self.roots : roots // ignore: cast_nullable_to_non_nullable
as List<Category>,promoStrip: freezed == promoStrip ? _self.promoStrip : promoStrip // ignore: cast_nullable_to_non_nullable
as PromoStrip?,
  ));
}
/// Create a copy of CategoryCatalog
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PromoStripCopyWith<$Res>? get promoStrip {
    if (_self.promoStrip == null) {
    return null;
  }

  return $PromoStripCopyWith<$Res>(_self.promoStrip!, (value) {
    return _then(_self.copyWith(promoStrip: value));
  });
}
}


/// Adds pattern-matching-related methods to [CategoryCatalog].
extension CategoryCatalogPatterns on CategoryCatalog {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CategoryCatalog value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CategoryCatalog() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CategoryCatalog value)  $default,){
final _that = this;
switch (_that) {
case _CategoryCatalog():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CategoryCatalog value)?  $default,){
final _that = this;
switch (_that) {
case _CategoryCatalog() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Category> roots,  PromoStrip? promoStrip)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CategoryCatalog() when $default != null:
return $default(_that.roots,_that.promoStrip);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Category> roots,  PromoStrip? promoStrip)  $default,) {final _that = this;
switch (_that) {
case _CategoryCatalog():
return $default(_that.roots,_that.promoStrip);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Category> roots,  PromoStrip? promoStrip)?  $default,) {final _that = this;
switch (_that) {
case _CategoryCatalog() when $default != null:
return $default(_that.roots,_that.promoStrip);case _:
  return null;

}
}

}

/// @nodoc


class _CategoryCatalog implements CategoryCatalog {
  const _CategoryCatalog({final  List<Category> roots = const <Category>[], this.promoStrip}): _roots = roots;
  

 final  List<Category> _roots;
@override@JsonKey() List<Category> get roots {
  if (_roots is EqualUnmodifiableListView) return _roots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_roots);
}

@override final  PromoStrip? promoStrip;

/// Create a copy of CategoryCatalog
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategoryCatalogCopyWith<_CategoryCatalog> get copyWith => __$CategoryCatalogCopyWithImpl<_CategoryCatalog>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CategoryCatalog&&const DeepCollectionEquality().equals(other._roots, _roots)&&(identical(other.promoStrip, promoStrip) || other.promoStrip == promoStrip));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_roots),promoStrip);

@override
String toString() {
  return 'CategoryCatalog(roots: $roots, promoStrip: $promoStrip)';
}


}

/// @nodoc
abstract mixin class _$CategoryCatalogCopyWith<$Res> implements $CategoryCatalogCopyWith<$Res> {
  factory _$CategoryCatalogCopyWith(_CategoryCatalog value, $Res Function(_CategoryCatalog) _then) = __$CategoryCatalogCopyWithImpl;
@override @useResult
$Res call({
 List<Category> roots, PromoStrip? promoStrip
});


@override $PromoStripCopyWith<$Res>? get promoStrip;

}
/// @nodoc
class __$CategoryCatalogCopyWithImpl<$Res>
    implements _$CategoryCatalogCopyWith<$Res> {
  __$CategoryCatalogCopyWithImpl(this._self, this._then);

  final _CategoryCatalog _self;
  final $Res Function(_CategoryCatalog) _then;

/// Create a copy of CategoryCatalog
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? roots = null,Object? promoStrip = freezed,}) {
  return _then(_CategoryCatalog(
roots: null == roots ? _self._roots : roots // ignore: cast_nullable_to_non_nullable
as List<Category>,promoStrip: freezed == promoStrip ? _self.promoStrip : promoStrip // ignore: cast_nullable_to_non_nullable
as PromoStrip?,
  ));
}

/// Create a copy of CategoryCatalog
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PromoStripCopyWith<$Res>? get promoStrip {
    if (_self.promoStrip == null) {
    return null;
  }

  return $PromoStripCopyWith<$Res>(_self.promoStrip!, (value) {
    return _then(_self.copyWith(promoStrip: value));
  });
}
}

/// @nodoc
mixin _$ProductFacets {

 List<Brand> get brands; List<String> get sizes; List<ColorOption> get colors; List<String> get fits; List<String> get seasons;/// Tranches d'âge présentes (codes de l'API, dans l'ordre 0-2 → 14-18).
 List<String> get ageRanges; double get minPrice; double get maxPrice;
/// Create a copy of ProductFacets
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductFacetsCopyWith<ProductFacets> get copyWith => _$ProductFacetsCopyWithImpl<ProductFacets>(this as ProductFacets, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductFacets&&const DeepCollectionEquality().equals(other.brands, brands)&&const DeepCollectionEquality().equals(other.sizes, sizes)&&const DeepCollectionEquality().equals(other.colors, colors)&&const DeepCollectionEquality().equals(other.fits, fits)&&const DeepCollectionEquality().equals(other.seasons, seasons)&&const DeepCollectionEquality().equals(other.ageRanges, ageRanges)&&(identical(other.minPrice, minPrice) || other.minPrice == minPrice)&&(identical(other.maxPrice, maxPrice) || other.maxPrice == maxPrice));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(brands),const DeepCollectionEquality().hash(sizes),const DeepCollectionEquality().hash(colors),const DeepCollectionEquality().hash(fits),const DeepCollectionEquality().hash(seasons),const DeepCollectionEquality().hash(ageRanges),minPrice,maxPrice);

@override
String toString() {
  return 'ProductFacets(brands: $brands, sizes: $sizes, colors: $colors, fits: $fits, seasons: $seasons, ageRanges: $ageRanges, minPrice: $minPrice, maxPrice: $maxPrice)';
}


}

/// @nodoc
abstract mixin class $ProductFacetsCopyWith<$Res>  {
  factory $ProductFacetsCopyWith(ProductFacets value, $Res Function(ProductFacets) _then) = _$ProductFacetsCopyWithImpl;
@useResult
$Res call({
 List<Brand> brands, List<String> sizes, List<ColorOption> colors, List<String> fits, List<String> seasons, List<String> ageRanges, double minPrice, double maxPrice
});




}
/// @nodoc
class _$ProductFacetsCopyWithImpl<$Res>
    implements $ProductFacetsCopyWith<$Res> {
  _$ProductFacetsCopyWithImpl(this._self, this._then);

  final ProductFacets _self;
  final $Res Function(ProductFacets) _then;

/// Create a copy of ProductFacets
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? brands = null,Object? sizes = null,Object? colors = null,Object? fits = null,Object? seasons = null,Object? ageRanges = null,Object? minPrice = null,Object? maxPrice = null,}) {
  return _then(_self.copyWith(
brands: null == brands ? _self.brands : brands // ignore: cast_nullable_to_non_nullable
as List<Brand>,sizes: null == sizes ? _self.sizes : sizes // ignore: cast_nullable_to_non_nullable
as List<String>,colors: null == colors ? _self.colors : colors // ignore: cast_nullable_to_non_nullable
as List<ColorOption>,fits: null == fits ? _self.fits : fits // ignore: cast_nullable_to_non_nullable
as List<String>,seasons: null == seasons ? _self.seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<String>,ageRanges: null == ageRanges ? _self.ageRanges : ageRanges // ignore: cast_nullable_to_non_nullable
as List<String>,minPrice: null == minPrice ? _self.minPrice : minPrice // ignore: cast_nullable_to_non_nullable
as double,maxPrice: null == maxPrice ? _self.maxPrice : maxPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductFacets].
extension ProductFacetsPatterns on ProductFacets {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductFacets value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductFacets() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductFacets value)  $default,){
final _that = this;
switch (_that) {
case _ProductFacets():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductFacets value)?  $default,){
final _that = this;
switch (_that) {
case _ProductFacets() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Brand> brands,  List<String> sizes,  List<ColorOption> colors,  List<String> fits,  List<String> seasons,  List<String> ageRanges,  double minPrice,  double maxPrice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductFacets() when $default != null:
return $default(_that.brands,_that.sizes,_that.colors,_that.fits,_that.seasons,_that.ageRanges,_that.minPrice,_that.maxPrice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Brand> brands,  List<String> sizes,  List<ColorOption> colors,  List<String> fits,  List<String> seasons,  List<String> ageRanges,  double minPrice,  double maxPrice)  $default,) {final _that = this;
switch (_that) {
case _ProductFacets():
return $default(_that.brands,_that.sizes,_that.colors,_that.fits,_that.seasons,_that.ageRanges,_that.minPrice,_that.maxPrice);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Brand> brands,  List<String> sizes,  List<ColorOption> colors,  List<String> fits,  List<String> seasons,  List<String> ageRanges,  double minPrice,  double maxPrice)?  $default,) {final _that = this;
switch (_that) {
case _ProductFacets() when $default != null:
return $default(_that.brands,_that.sizes,_that.colors,_that.fits,_that.seasons,_that.ageRanges,_that.minPrice,_that.maxPrice);case _:
  return null;

}
}

}

/// @nodoc


class _ProductFacets implements ProductFacets {
  const _ProductFacets({final  List<Brand> brands = const <Brand>[], final  List<String> sizes = const <String>[], final  List<ColorOption> colors = const <ColorOption>[], final  List<String> fits = const <String>[], final  List<String> seasons = const <String>[], final  List<String> ageRanges = const <String>[], this.minPrice = 0, this.maxPrice = 0}): _brands = brands,_sizes = sizes,_colors = colors,_fits = fits,_seasons = seasons,_ageRanges = ageRanges;
  

 final  List<Brand> _brands;
@override@JsonKey() List<Brand> get brands {
  if (_brands is EqualUnmodifiableListView) return _brands;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_brands);
}

 final  List<String> _sizes;
@override@JsonKey() List<String> get sizes {
  if (_sizes is EqualUnmodifiableListView) return _sizes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sizes);
}

 final  List<ColorOption> _colors;
@override@JsonKey() List<ColorOption> get colors {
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

/// Tranches d'âge présentes (codes de l'API, dans l'ordre 0-2 → 14-18).
 final  List<String> _ageRanges;
/// Tranches d'âge présentes (codes de l'API, dans l'ordre 0-2 → 14-18).
@override@JsonKey() List<String> get ageRanges {
  if (_ageRanges is EqualUnmodifiableListView) return _ageRanges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ageRanges);
}

@override@JsonKey() final  double minPrice;
@override@JsonKey() final  double maxPrice;

/// Create a copy of ProductFacets
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductFacetsCopyWith<_ProductFacets> get copyWith => __$ProductFacetsCopyWithImpl<_ProductFacets>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductFacets&&const DeepCollectionEquality().equals(other._brands, _brands)&&const DeepCollectionEquality().equals(other._sizes, _sizes)&&const DeepCollectionEquality().equals(other._colors, _colors)&&const DeepCollectionEquality().equals(other._fits, _fits)&&const DeepCollectionEquality().equals(other._seasons, _seasons)&&const DeepCollectionEquality().equals(other._ageRanges, _ageRanges)&&(identical(other.minPrice, minPrice) || other.minPrice == minPrice)&&(identical(other.maxPrice, maxPrice) || other.maxPrice == maxPrice));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_brands),const DeepCollectionEquality().hash(_sizes),const DeepCollectionEquality().hash(_colors),const DeepCollectionEquality().hash(_fits),const DeepCollectionEquality().hash(_seasons),const DeepCollectionEquality().hash(_ageRanges),minPrice,maxPrice);

@override
String toString() {
  return 'ProductFacets(brands: $brands, sizes: $sizes, colors: $colors, fits: $fits, seasons: $seasons, ageRanges: $ageRanges, minPrice: $minPrice, maxPrice: $maxPrice)';
}


}

/// @nodoc
abstract mixin class _$ProductFacetsCopyWith<$Res> implements $ProductFacetsCopyWith<$Res> {
  factory _$ProductFacetsCopyWith(_ProductFacets value, $Res Function(_ProductFacets) _then) = __$ProductFacetsCopyWithImpl;
@override @useResult
$Res call({
 List<Brand> brands, List<String> sizes, List<ColorOption> colors, List<String> fits, List<String> seasons, List<String> ageRanges, double minPrice, double maxPrice
});




}
/// @nodoc
class __$ProductFacetsCopyWithImpl<$Res>
    implements _$ProductFacetsCopyWith<$Res> {
  __$ProductFacetsCopyWithImpl(this._self, this._then);

  final _ProductFacets _self;
  final $Res Function(_ProductFacets) _then;

/// Create a copy of ProductFacets
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? brands = null,Object? sizes = null,Object? colors = null,Object? fits = null,Object? seasons = null,Object? ageRanges = null,Object? minPrice = null,Object? maxPrice = null,}) {
  return _then(_ProductFacets(
brands: null == brands ? _self._brands : brands // ignore: cast_nullable_to_non_nullable
as List<Brand>,sizes: null == sizes ? _self._sizes : sizes // ignore: cast_nullable_to_non_nullable
as List<String>,colors: null == colors ? _self._colors : colors // ignore: cast_nullable_to_non_nullable
as List<ColorOption>,fits: null == fits ? _self._fits : fits // ignore: cast_nullable_to_non_nullable
as List<String>,seasons: null == seasons ? _self._seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<String>,ageRanges: null == ageRanges ? _self._ageRanges : ageRanges // ignore: cast_nullable_to_non_nullable
as List<String>,minPrice: null == minPrice ? _self.minPrice : minPrice // ignore: cast_nullable_to_non_nullable
as double,maxPrice: null == maxPrice ? _self.maxPrice : maxPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
mixin _$SearchSuggestions {

 List<Product> get products; List<Category> get categories;
/// Create a copy of SearchSuggestions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchSuggestionsCopyWith<SearchSuggestions> get copyWith => _$SearchSuggestionsCopyWithImpl<SearchSuggestions>(this as SearchSuggestions, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchSuggestions&&const DeepCollectionEquality().equals(other.products, products)&&const DeepCollectionEquality().equals(other.categories, categories));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(products),const DeepCollectionEquality().hash(categories));

@override
String toString() {
  return 'SearchSuggestions(products: $products, categories: $categories)';
}


}

/// @nodoc
abstract mixin class $SearchSuggestionsCopyWith<$Res>  {
  factory $SearchSuggestionsCopyWith(SearchSuggestions value, $Res Function(SearchSuggestions) _then) = _$SearchSuggestionsCopyWithImpl;
@useResult
$Res call({
 List<Product> products, List<Category> categories
});




}
/// @nodoc
class _$SearchSuggestionsCopyWithImpl<$Res>
    implements $SearchSuggestionsCopyWith<$Res> {
  _$SearchSuggestionsCopyWithImpl(this._self, this._then);

  final SearchSuggestions _self;
  final $Res Function(SearchSuggestions) _then;

/// Create a copy of SearchSuggestions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? products = null,Object? categories = null,}) {
  return _then(_self.copyWith(
products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<Product>,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,
  ));
}

}


/// Adds pattern-matching-related methods to [SearchSuggestions].
extension SearchSuggestionsPatterns on SearchSuggestions {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchSuggestions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchSuggestions() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchSuggestions value)  $default,){
final _that = this;
switch (_that) {
case _SearchSuggestions():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchSuggestions value)?  $default,){
final _that = this;
switch (_that) {
case _SearchSuggestions() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Product> products,  List<Category> categories)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchSuggestions() when $default != null:
return $default(_that.products,_that.categories);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Product> products,  List<Category> categories)  $default,) {final _that = this;
switch (_that) {
case _SearchSuggestions():
return $default(_that.products,_that.categories);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Product> products,  List<Category> categories)?  $default,) {final _that = this;
switch (_that) {
case _SearchSuggestions() when $default != null:
return $default(_that.products,_that.categories);case _:
  return null;

}
}

}

/// @nodoc


class _SearchSuggestions extends SearchSuggestions {
  const _SearchSuggestions({final  List<Product> products = const <Product>[], final  List<Category> categories = const <Category>[]}): _products = products,_categories = categories,super._();
  

 final  List<Product> _products;
@override@JsonKey() List<Product> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

 final  List<Category> _categories;
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}


/// Create a copy of SearchSuggestions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchSuggestionsCopyWith<_SearchSuggestions> get copyWith => __$SearchSuggestionsCopyWithImpl<_SearchSuggestions>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchSuggestions&&const DeepCollectionEquality().equals(other._products, _products)&&const DeepCollectionEquality().equals(other._categories, _categories));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_products),const DeepCollectionEquality().hash(_categories));

@override
String toString() {
  return 'SearchSuggestions(products: $products, categories: $categories)';
}


}

/// @nodoc
abstract mixin class _$SearchSuggestionsCopyWith<$Res> implements $SearchSuggestionsCopyWith<$Res> {
  factory _$SearchSuggestionsCopyWith(_SearchSuggestions value, $Res Function(_SearchSuggestions) _then) = __$SearchSuggestionsCopyWithImpl;
@override @useResult
$Res call({
 List<Product> products, List<Category> categories
});




}
/// @nodoc
class __$SearchSuggestionsCopyWithImpl<$Res>
    implements _$SearchSuggestionsCopyWith<$Res> {
  __$SearchSuggestionsCopyWithImpl(this._self, this._then);

  final _SearchSuggestions _self;
  final $Res Function(_SearchSuggestions) _then;

/// Create a copy of SearchSuggestions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? products = null,Object? categories = null,}) {
  return _then(_SearchSuggestions(
products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<Product>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,
  ));
}


}

// dart format on
