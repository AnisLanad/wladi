// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'image_search.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ImageSearchQuota implements DiagnosticableTreeMixin {

 int get limit; int get used; int get remaining;
/// Create a copy of ImageSearchQuota
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageSearchQuotaCopyWith<ImageSearchQuota> get copyWith => _$ImageSearchQuotaCopyWithImpl<ImageSearchQuota>(this as ImageSearchQuota, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ImageSearchQuota'))
    ..add(DiagnosticsProperty('limit', limit))..add(DiagnosticsProperty('used', used))..add(DiagnosticsProperty('remaining', remaining));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageSearchQuota&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.used, used) || other.used == used)&&(identical(other.remaining, remaining) || other.remaining == remaining));
}


@override
int get hashCode => Object.hash(runtimeType,limit,used,remaining);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ImageSearchQuota(limit: $limit, used: $used, remaining: $remaining)';
}


}

/// @nodoc
abstract mixin class $ImageSearchQuotaCopyWith<$Res>  {
  factory $ImageSearchQuotaCopyWith(ImageSearchQuota value, $Res Function(ImageSearchQuota) _then) = _$ImageSearchQuotaCopyWithImpl;
@useResult
$Res call({
 int limit, int used, int remaining
});




}
/// @nodoc
class _$ImageSearchQuotaCopyWithImpl<$Res>
    implements $ImageSearchQuotaCopyWith<$Res> {
  _$ImageSearchQuotaCopyWithImpl(this._self, this._then);

  final ImageSearchQuota _self;
  final $Res Function(ImageSearchQuota) _then;

/// Create a copy of ImageSearchQuota
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? limit = null,Object? used = null,Object? remaining = null,}) {
  return _then(_self.copyWith(
limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,used: null == used ? _self.used : used // ignore: cast_nullable_to_non_nullable
as int,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ImageSearchQuota].
extension ImageSearchQuotaPatterns on ImageSearchQuota {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImageSearchQuota value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImageSearchQuota() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImageSearchQuota value)  $default,){
final _that = this;
switch (_that) {
case _ImageSearchQuota():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImageSearchQuota value)?  $default,){
final _that = this;
switch (_that) {
case _ImageSearchQuota() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int limit,  int used,  int remaining)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageSearchQuota() when $default != null:
return $default(_that.limit,_that.used,_that.remaining);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int limit,  int used,  int remaining)  $default,) {final _that = this;
switch (_that) {
case _ImageSearchQuota():
return $default(_that.limit,_that.used,_that.remaining);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int limit,  int used,  int remaining)?  $default,) {final _that = this;
switch (_that) {
case _ImageSearchQuota() when $default != null:
return $default(_that.limit,_that.used,_that.remaining);case _:
  return null;

}
}

}

/// @nodoc


class _ImageSearchQuota with DiagnosticableTreeMixin implements ImageSearchQuota {
  const _ImageSearchQuota({required this.limit, required this.used, required this.remaining});
  

@override final  int limit;
@override final  int used;
@override final  int remaining;

/// Create a copy of ImageSearchQuota
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageSearchQuotaCopyWith<_ImageSearchQuota> get copyWith => __$ImageSearchQuotaCopyWithImpl<_ImageSearchQuota>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ImageSearchQuota'))
    ..add(DiagnosticsProperty('limit', limit))..add(DiagnosticsProperty('used', used))..add(DiagnosticsProperty('remaining', remaining));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageSearchQuota&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.used, used) || other.used == used)&&(identical(other.remaining, remaining) || other.remaining == remaining));
}


@override
int get hashCode => Object.hash(runtimeType,limit,used,remaining);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ImageSearchQuota(limit: $limit, used: $used, remaining: $remaining)';
}


}

/// @nodoc
abstract mixin class _$ImageSearchQuotaCopyWith<$Res> implements $ImageSearchQuotaCopyWith<$Res> {
  factory _$ImageSearchQuotaCopyWith(_ImageSearchQuota value, $Res Function(_ImageSearchQuota) _then) = __$ImageSearchQuotaCopyWithImpl;
@override @useResult
$Res call({
 int limit, int used, int remaining
});




}
/// @nodoc
class __$ImageSearchQuotaCopyWithImpl<$Res>
    implements _$ImageSearchQuotaCopyWith<$Res> {
  __$ImageSearchQuotaCopyWithImpl(this._self, this._then);

  final _ImageSearchQuota _self;
  final $Res Function(_ImageSearchQuota) _then;

/// Create a copy of ImageSearchQuota
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? limit = null,Object? used = null,Object? remaining = null,}) {
  return _then(_ImageSearchQuota(
limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,used: null == used ? _self.used : used // ignore: cast_nullable_to_non_nullable
as int,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$ImageSearchConfig implements DiagnosticableTreeMixin {

 bool get enabled; int get maxUploadMb; ImageSearchQuota? get quota;
/// Create a copy of ImageSearchConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageSearchConfigCopyWith<ImageSearchConfig> get copyWith => _$ImageSearchConfigCopyWithImpl<ImageSearchConfig>(this as ImageSearchConfig, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ImageSearchConfig'))
    ..add(DiagnosticsProperty('enabled', enabled))..add(DiagnosticsProperty('maxUploadMb', maxUploadMb))..add(DiagnosticsProperty('quota', quota));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageSearchConfig&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.maxUploadMb, maxUploadMb) || other.maxUploadMb == maxUploadMb)&&(identical(other.quota, quota) || other.quota == quota));
}


@override
int get hashCode => Object.hash(runtimeType,enabled,maxUploadMb,quota);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ImageSearchConfig(enabled: $enabled, maxUploadMb: $maxUploadMb, quota: $quota)';
}


}

/// @nodoc
abstract mixin class $ImageSearchConfigCopyWith<$Res>  {
  factory $ImageSearchConfigCopyWith(ImageSearchConfig value, $Res Function(ImageSearchConfig) _then) = _$ImageSearchConfigCopyWithImpl;
@useResult
$Res call({
 bool enabled, int maxUploadMb, ImageSearchQuota? quota
});


$ImageSearchQuotaCopyWith<$Res>? get quota;

}
/// @nodoc
class _$ImageSearchConfigCopyWithImpl<$Res>
    implements $ImageSearchConfigCopyWith<$Res> {
  _$ImageSearchConfigCopyWithImpl(this._self, this._then);

  final ImageSearchConfig _self;
  final $Res Function(ImageSearchConfig) _then;

/// Create a copy of ImageSearchConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? maxUploadMb = null,Object? quota = freezed,}) {
  return _then(_self.copyWith(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,maxUploadMb: null == maxUploadMb ? _self.maxUploadMb : maxUploadMb // ignore: cast_nullable_to_non_nullable
as int,quota: freezed == quota ? _self.quota : quota // ignore: cast_nullable_to_non_nullable
as ImageSearchQuota?,
  ));
}
/// Create a copy of ImageSearchConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageSearchQuotaCopyWith<$Res>? get quota {
    if (_self.quota == null) {
    return null;
  }

  return $ImageSearchQuotaCopyWith<$Res>(_self.quota!, (value) {
    return _then(_self.copyWith(quota: value));
  });
}
}


/// Adds pattern-matching-related methods to [ImageSearchConfig].
extension ImageSearchConfigPatterns on ImageSearchConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImageSearchConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImageSearchConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImageSearchConfig value)  $default,){
final _that = this;
switch (_that) {
case _ImageSearchConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImageSearchConfig value)?  $default,){
final _that = this;
switch (_that) {
case _ImageSearchConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  int maxUploadMb,  ImageSearchQuota? quota)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageSearchConfig() when $default != null:
return $default(_that.enabled,_that.maxUploadMb,_that.quota);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  int maxUploadMb,  ImageSearchQuota? quota)  $default,) {final _that = this;
switch (_that) {
case _ImageSearchConfig():
return $default(_that.enabled,_that.maxUploadMb,_that.quota);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  int maxUploadMb,  ImageSearchQuota? quota)?  $default,) {final _that = this;
switch (_that) {
case _ImageSearchConfig() when $default != null:
return $default(_that.enabled,_that.maxUploadMb,_that.quota);case _:
  return null;

}
}

}

/// @nodoc


class _ImageSearchConfig with DiagnosticableTreeMixin implements ImageSearchConfig {
  const _ImageSearchConfig({this.enabled = false, this.maxUploadMb = 8, this.quota});
  

@override@JsonKey() final  bool enabled;
@override@JsonKey() final  int maxUploadMb;
@override final  ImageSearchQuota? quota;

/// Create a copy of ImageSearchConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageSearchConfigCopyWith<_ImageSearchConfig> get copyWith => __$ImageSearchConfigCopyWithImpl<_ImageSearchConfig>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ImageSearchConfig'))
    ..add(DiagnosticsProperty('enabled', enabled))..add(DiagnosticsProperty('maxUploadMb', maxUploadMb))..add(DiagnosticsProperty('quota', quota));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageSearchConfig&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.maxUploadMb, maxUploadMb) || other.maxUploadMb == maxUploadMb)&&(identical(other.quota, quota) || other.quota == quota));
}


@override
int get hashCode => Object.hash(runtimeType,enabled,maxUploadMb,quota);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ImageSearchConfig(enabled: $enabled, maxUploadMb: $maxUploadMb, quota: $quota)';
}


}

/// @nodoc
abstract mixin class _$ImageSearchConfigCopyWith<$Res> implements $ImageSearchConfigCopyWith<$Res> {
  factory _$ImageSearchConfigCopyWith(_ImageSearchConfig value, $Res Function(_ImageSearchConfig) _then) = __$ImageSearchConfigCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, int maxUploadMb, ImageSearchQuota? quota
});


@override $ImageSearchQuotaCopyWith<$Res>? get quota;

}
/// @nodoc
class __$ImageSearchConfigCopyWithImpl<$Res>
    implements _$ImageSearchConfigCopyWith<$Res> {
  __$ImageSearchConfigCopyWithImpl(this._self, this._then);

  final _ImageSearchConfig _self;
  final $Res Function(_ImageSearchConfig) _then;

/// Create a copy of ImageSearchConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? maxUploadMb = null,Object? quota = freezed,}) {
  return _then(_ImageSearchConfig(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,maxUploadMb: null == maxUploadMb ? _self.maxUploadMb : maxUploadMb // ignore: cast_nullable_to_non_nullable
as int,quota: freezed == quota ? _self.quota : quota // ignore: cast_nullable_to_non_nullable
as ImageSearchQuota?,
  ));
}

/// Create a copy of ImageSearchConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageSearchQuotaCopyWith<$Res>? get quota {
    if (_self.quota == null) {
    return null;
  }

  return $ImageSearchQuotaCopyWith<$Res>(_self.quota!, (value) {
    return _then(_self.copyWith(quota: value));
  });
}
}

/// @nodoc
mixin _$ImageSearchResult implements DiagnosticableTreeMixin {

 List<Product> get products; ImageSearchMatch get match;/// Catégorie de l'article le plus ressemblant (lien « Voir plus dans… »).
 Category? get category; ImageSearchQuota? get quota;
/// Create a copy of ImageSearchResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageSearchResultCopyWith<ImageSearchResult> get copyWith => _$ImageSearchResultCopyWithImpl<ImageSearchResult>(this as ImageSearchResult, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ImageSearchResult'))
    ..add(DiagnosticsProperty('products', products))..add(DiagnosticsProperty('match', match))..add(DiagnosticsProperty('category', category))..add(DiagnosticsProperty('quota', quota));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageSearchResult&&const DeepCollectionEquality().equals(other.products, products)&&(identical(other.match, match) || other.match == match)&&(identical(other.category, category) || other.category == category)&&(identical(other.quota, quota) || other.quota == quota));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(products),match,category,quota);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ImageSearchResult(products: $products, match: $match, category: $category, quota: $quota)';
}


}

/// @nodoc
abstract mixin class $ImageSearchResultCopyWith<$Res>  {
  factory $ImageSearchResultCopyWith(ImageSearchResult value, $Res Function(ImageSearchResult) _then) = _$ImageSearchResultCopyWithImpl;
@useResult
$Res call({
 List<Product> products, ImageSearchMatch match, Category? category, ImageSearchQuota? quota
});


$CategoryCopyWith<$Res>? get category;$ImageSearchQuotaCopyWith<$Res>? get quota;

}
/// @nodoc
class _$ImageSearchResultCopyWithImpl<$Res>
    implements $ImageSearchResultCopyWith<$Res> {
  _$ImageSearchResultCopyWithImpl(this._self, this._then);

  final ImageSearchResult _self;
  final $Res Function(ImageSearchResult) _then;

/// Create a copy of ImageSearchResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? products = null,Object? match = null,Object? category = freezed,Object? quota = freezed,}) {
  return _then(_self.copyWith(
products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<Product>,match: null == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as ImageSearchMatch,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as Category?,quota: freezed == quota ? _self.quota : quota // ignore: cast_nullable_to_non_nullable
as ImageSearchQuota?,
  ));
}
/// Create a copy of ImageSearchResult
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
}/// Create a copy of ImageSearchResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageSearchQuotaCopyWith<$Res>? get quota {
    if (_self.quota == null) {
    return null;
  }

  return $ImageSearchQuotaCopyWith<$Res>(_self.quota!, (value) {
    return _then(_self.copyWith(quota: value));
  });
}
}


/// Adds pattern-matching-related methods to [ImageSearchResult].
extension ImageSearchResultPatterns on ImageSearchResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImageSearchResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImageSearchResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImageSearchResult value)  $default,){
final _that = this;
switch (_that) {
case _ImageSearchResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImageSearchResult value)?  $default,){
final _that = this;
switch (_that) {
case _ImageSearchResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Product> products,  ImageSearchMatch match,  Category? category,  ImageSearchQuota? quota)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageSearchResult() when $default != null:
return $default(_that.products,_that.match,_that.category,_that.quota);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Product> products,  ImageSearchMatch match,  Category? category,  ImageSearchQuota? quota)  $default,) {final _that = this;
switch (_that) {
case _ImageSearchResult():
return $default(_that.products,_that.match,_that.category,_that.quota);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Product> products,  ImageSearchMatch match,  Category? category,  ImageSearchQuota? quota)?  $default,) {final _that = this;
switch (_that) {
case _ImageSearchResult() when $default != null:
return $default(_that.products,_that.match,_that.category,_that.quota);case _:
  return null;

}
}

}

/// @nodoc


class _ImageSearchResult extends ImageSearchResult with DiagnosticableTreeMixin {
  const _ImageSearchResult({final  List<Product> products = const <Product>[], this.match = ImageSearchMatch.none, this.category, this.quota}): _products = products,super._();
  

 final  List<Product> _products;
@override@JsonKey() List<Product> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

@override@JsonKey() final  ImageSearchMatch match;
/// Catégorie de l'article le plus ressemblant (lien « Voir plus dans… »).
@override final  Category? category;
@override final  ImageSearchQuota? quota;

/// Create a copy of ImageSearchResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageSearchResultCopyWith<_ImageSearchResult> get copyWith => __$ImageSearchResultCopyWithImpl<_ImageSearchResult>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ImageSearchResult'))
    ..add(DiagnosticsProperty('products', products))..add(DiagnosticsProperty('match', match))..add(DiagnosticsProperty('category', category))..add(DiagnosticsProperty('quota', quota));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageSearchResult&&const DeepCollectionEquality().equals(other._products, _products)&&(identical(other.match, match) || other.match == match)&&(identical(other.category, category) || other.category == category)&&(identical(other.quota, quota) || other.quota == quota));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_products),match,category,quota);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ImageSearchResult(products: $products, match: $match, category: $category, quota: $quota)';
}


}

/// @nodoc
abstract mixin class _$ImageSearchResultCopyWith<$Res> implements $ImageSearchResultCopyWith<$Res> {
  factory _$ImageSearchResultCopyWith(_ImageSearchResult value, $Res Function(_ImageSearchResult) _then) = __$ImageSearchResultCopyWithImpl;
@override @useResult
$Res call({
 List<Product> products, ImageSearchMatch match, Category? category, ImageSearchQuota? quota
});


@override $CategoryCopyWith<$Res>? get category;@override $ImageSearchQuotaCopyWith<$Res>? get quota;

}
/// @nodoc
class __$ImageSearchResultCopyWithImpl<$Res>
    implements _$ImageSearchResultCopyWith<$Res> {
  __$ImageSearchResultCopyWithImpl(this._self, this._then);

  final _ImageSearchResult _self;
  final $Res Function(_ImageSearchResult) _then;

/// Create a copy of ImageSearchResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? products = null,Object? match = null,Object? category = freezed,Object? quota = freezed,}) {
  return _then(_ImageSearchResult(
products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<Product>,match: null == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as ImageSearchMatch,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as Category?,quota: freezed == quota ? _self.quota : quota // ignore: cast_nullable_to_non_nullable
as ImageSearchQuota?,
  ));
}

/// Create a copy of ImageSearchResult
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
}/// Create a copy of ImageSearchResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageSearchQuotaCopyWith<$Res>? get quota {
    if (_self.quota == null) {
    return null;
  }

  return $ImageSearchQuotaCopyWith<$Res>(_self.quota!, (value) {
    return _then(_self.copyWith(quota: value));
  });
}
}

// dart format on
