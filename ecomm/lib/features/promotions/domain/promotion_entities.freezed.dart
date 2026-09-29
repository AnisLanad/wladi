// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'promotion_entities.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PromotionOffer {

 int get id; String get name; String get description;/// Remise lisible : « -30% » ou « -500.00 DZD ».
 String get label; DateTime? get endsAt; int get productCount; List<Product> get products;
/// Create a copy of PromotionOffer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PromotionOfferCopyWith<PromotionOffer> get copyWith => _$PromotionOfferCopyWithImpl<PromotionOffer>(this as PromotionOffer, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PromotionOffer&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.label, label) || other.label == label)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.productCount, productCount) || other.productCount == productCount)&&const DeepCollectionEquality().equals(other.products, products));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,description,label,endsAt,productCount,const DeepCollectionEquality().hash(products));

@override
String toString() {
  return 'PromotionOffer(id: $id, name: $name, description: $description, label: $label, endsAt: $endsAt, productCount: $productCount, products: $products)';
}


}

/// @nodoc
abstract mixin class $PromotionOfferCopyWith<$Res>  {
  factory $PromotionOfferCopyWith(PromotionOffer value, $Res Function(PromotionOffer) _then) = _$PromotionOfferCopyWithImpl;
@useResult
$Res call({
 int id, String name, String description, String label, DateTime? endsAt, int productCount, List<Product> products
});




}
/// @nodoc
class _$PromotionOfferCopyWithImpl<$Res>
    implements $PromotionOfferCopyWith<$Res> {
  _$PromotionOfferCopyWithImpl(this._self, this._then);

  final PromotionOffer _self;
  final $Res Function(PromotionOffer) _then;

/// Create a copy of PromotionOffer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = null,Object? label = null,Object? endsAt = freezed,Object? productCount = null,Object? products = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,productCount: null == productCount ? _self.productCount : productCount // ignore: cast_nullable_to_non_nullable
as int,products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<Product>,
  ));
}

}


/// Adds pattern-matching-related methods to [PromotionOffer].
extension PromotionOfferPatterns on PromotionOffer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PromotionOffer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PromotionOffer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PromotionOffer value)  $default,){
final _that = this;
switch (_that) {
case _PromotionOffer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PromotionOffer value)?  $default,){
final _that = this;
switch (_that) {
case _PromotionOffer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String description,  String label,  DateTime? endsAt,  int productCount,  List<Product> products)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PromotionOffer() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.label,_that.endsAt,_that.productCount,_that.products);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String description,  String label,  DateTime? endsAt,  int productCount,  List<Product> products)  $default,) {final _that = this;
switch (_that) {
case _PromotionOffer():
return $default(_that.id,_that.name,_that.description,_that.label,_that.endsAt,_that.productCount,_that.products);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String description,  String label,  DateTime? endsAt,  int productCount,  List<Product> products)?  $default,) {final _that = this;
switch (_that) {
case _PromotionOffer() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.label,_that.endsAt,_that.productCount,_that.products);case _:
  return null;

}
}

}

/// @nodoc


class _PromotionOffer implements PromotionOffer {
  const _PromotionOffer({required this.id, required this.name, this.description = '', this.label = '', this.endsAt, this.productCount = 0, final  List<Product> products = const <Product>[]}): _products = products;
  

@override final  int id;
@override final  String name;
@override@JsonKey() final  String description;
/// Remise lisible : « -30% » ou « -500.00 DZD ».
@override@JsonKey() final  String label;
@override final  DateTime? endsAt;
@override@JsonKey() final  int productCount;
 final  List<Product> _products;
@override@JsonKey() List<Product> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}


/// Create a copy of PromotionOffer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PromotionOfferCopyWith<_PromotionOffer> get copyWith => __$PromotionOfferCopyWithImpl<_PromotionOffer>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PromotionOffer&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.label, label) || other.label == label)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.productCount, productCount) || other.productCount == productCount)&&const DeepCollectionEquality().equals(other._products, _products));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,description,label,endsAt,productCount,const DeepCollectionEquality().hash(_products));

@override
String toString() {
  return 'PromotionOffer(id: $id, name: $name, description: $description, label: $label, endsAt: $endsAt, productCount: $productCount, products: $products)';
}


}

/// @nodoc
abstract mixin class _$PromotionOfferCopyWith<$Res> implements $PromotionOfferCopyWith<$Res> {
  factory _$PromotionOfferCopyWith(_PromotionOffer value, $Res Function(_PromotionOffer) _then) = __$PromotionOfferCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String description, String label, DateTime? endsAt, int productCount, List<Product> products
});




}
/// @nodoc
class __$PromotionOfferCopyWithImpl<$Res>
    implements _$PromotionOfferCopyWith<$Res> {
  __$PromotionOfferCopyWithImpl(this._self, this._then);

  final _PromotionOffer _self;
  final $Res Function(_PromotionOffer) _then;

/// Create a copy of PromotionOffer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = null,Object? label = null,Object? endsAt = freezed,Object? productCount = null,Object? products = null,}) {
  return _then(_PromotionOffer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,productCount: null == productCount ? _self.productCount : productCount // ignore: cast_nullable_to_non_nullable
as int,products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<Product>,
  ));
}


}

/// @nodoc
mixin _$PublicCoupon {

 String get code; String get name; String get description; CouponType get type; double get value; double? get maxDiscount; double? get minOrderAmount; DateTime? get endsAt;
/// Create a copy of PublicCoupon
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PublicCouponCopyWith<PublicCoupon> get copyWith => _$PublicCouponCopyWithImpl<PublicCoupon>(this as PublicCoupon, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PublicCoupon&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.type, type) || other.type == type)&&(identical(other.value, value) || other.value == value)&&(identical(other.maxDiscount, maxDiscount) || other.maxDiscount == maxDiscount)&&(identical(other.minOrderAmount, minOrderAmount) || other.minOrderAmount == minOrderAmount)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt));
}


@override
int get hashCode => Object.hash(runtimeType,code,name,description,type,value,maxDiscount,minOrderAmount,endsAt);

@override
String toString() {
  return 'PublicCoupon(code: $code, name: $name, description: $description, type: $type, value: $value, maxDiscount: $maxDiscount, minOrderAmount: $minOrderAmount, endsAt: $endsAt)';
}


}

/// @nodoc
abstract mixin class $PublicCouponCopyWith<$Res>  {
  factory $PublicCouponCopyWith(PublicCoupon value, $Res Function(PublicCoupon) _then) = _$PublicCouponCopyWithImpl;
@useResult
$Res call({
 String code, String name, String description, CouponType type, double value, double? maxDiscount, double? minOrderAmount, DateTime? endsAt
});




}
/// @nodoc
class _$PublicCouponCopyWithImpl<$Res>
    implements $PublicCouponCopyWith<$Res> {
  _$PublicCouponCopyWithImpl(this._self, this._then);

  final PublicCoupon _self;
  final $Res Function(PublicCoupon) _then;

/// Create a copy of PublicCoupon
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? name = null,Object? description = null,Object? type = null,Object? value = null,Object? maxDiscount = freezed,Object? minOrderAmount = freezed,Object? endsAt = freezed,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CouponType,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as double,maxDiscount: freezed == maxDiscount ? _self.maxDiscount : maxDiscount // ignore: cast_nullable_to_non_nullable
as double?,minOrderAmount: freezed == minOrderAmount ? _self.minOrderAmount : minOrderAmount // ignore: cast_nullable_to_non_nullable
as double?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PublicCoupon].
extension PublicCouponPatterns on PublicCoupon {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PublicCoupon value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PublicCoupon() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PublicCoupon value)  $default,){
final _that = this;
switch (_that) {
case _PublicCoupon():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PublicCoupon value)?  $default,){
final _that = this;
switch (_that) {
case _PublicCoupon() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String name,  String description,  CouponType type,  double value,  double? maxDiscount,  double? minOrderAmount,  DateTime? endsAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PublicCoupon() when $default != null:
return $default(_that.code,_that.name,_that.description,_that.type,_that.value,_that.maxDiscount,_that.minOrderAmount,_that.endsAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String name,  String description,  CouponType type,  double value,  double? maxDiscount,  double? minOrderAmount,  DateTime? endsAt)  $default,) {final _that = this;
switch (_that) {
case _PublicCoupon():
return $default(_that.code,_that.name,_that.description,_that.type,_that.value,_that.maxDiscount,_that.minOrderAmount,_that.endsAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String name,  String description,  CouponType type,  double value,  double? maxDiscount,  double? minOrderAmount,  DateTime? endsAt)?  $default,) {final _that = this;
switch (_that) {
case _PublicCoupon() when $default != null:
return $default(_that.code,_that.name,_that.description,_that.type,_that.value,_that.maxDiscount,_that.minOrderAmount,_that.endsAt);case _:
  return null;

}
}

}

/// @nodoc


class _PublicCoupon implements PublicCoupon {
  const _PublicCoupon({required this.code, required this.name, this.description = '', this.type = CouponType.percent, this.value = 0, this.maxDiscount, this.minOrderAmount, this.endsAt});
  

@override final  String code;
@override final  String name;
@override@JsonKey() final  String description;
@override@JsonKey() final  CouponType type;
@override@JsonKey() final  double value;
@override final  double? maxDiscount;
@override final  double? minOrderAmount;
@override final  DateTime? endsAt;

/// Create a copy of PublicCoupon
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PublicCouponCopyWith<_PublicCoupon> get copyWith => __$PublicCouponCopyWithImpl<_PublicCoupon>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PublicCoupon&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.type, type) || other.type == type)&&(identical(other.value, value) || other.value == value)&&(identical(other.maxDiscount, maxDiscount) || other.maxDiscount == maxDiscount)&&(identical(other.minOrderAmount, minOrderAmount) || other.minOrderAmount == minOrderAmount)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt));
}


@override
int get hashCode => Object.hash(runtimeType,code,name,description,type,value,maxDiscount,minOrderAmount,endsAt);

@override
String toString() {
  return 'PublicCoupon(code: $code, name: $name, description: $description, type: $type, value: $value, maxDiscount: $maxDiscount, minOrderAmount: $minOrderAmount, endsAt: $endsAt)';
}


}

/// @nodoc
abstract mixin class _$PublicCouponCopyWith<$Res> implements $PublicCouponCopyWith<$Res> {
  factory _$PublicCouponCopyWith(_PublicCoupon value, $Res Function(_PublicCoupon) _then) = __$PublicCouponCopyWithImpl;
@override @useResult
$Res call({
 String code, String name, String description, CouponType type, double value, double? maxDiscount, double? minOrderAmount, DateTime? endsAt
});




}
/// @nodoc
class __$PublicCouponCopyWithImpl<$Res>
    implements _$PublicCouponCopyWith<$Res> {
  __$PublicCouponCopyWithImpl(this._self, this._then);

  final _PublicCoupon _self;
  final $Res Function(_PublicCoupon) _then;

/// Create a copy of PublicCoupon
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? name = null,Object? description = null,Object? type = null,Object? value = null,Object? maxDiscount = freezed,Object? minOrderAmount = freezed,Object? endsAt = freezed,}) {
  return _then(_PublicCoupon(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CouponType,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as double,maxDiscount: freezed == maxDiscount ? _self.maxDiscount : maxDiscount // ignore: cast_nullable_to_non_nullable
as double?,minOrderAmount: freezed == minOrderAmount ? _self.minOrderAmount : minOrderAmount // ignore: cast_nullable_to_non_nullable
as double?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$OffersFeed {

 List<PromotionOffer> get promotions; List<PublicCoupon> get coupons;
/// Create a copy of OffersFeed
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OffersFeedCopyWith<OffersFeed> get copyWith => _$OffersFeedCopyWithImpl<OffersFeed>(this as OffersFeed, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OffersFeed&&const DeepCollectionEquality().equals(other.promotions, promotions)&&const DeepCollectionEquality().equals(other.coupons, coupons));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(promotions),const DeepCollectionEquality().hash(coupons));

@override
String toString() {
  return 'OffersFeed(promotions: $promotions, coupons: $coupons)';
}


}

/// @nodoc
abstract mixin class $OffersFeedCopyWith<$Res>  {
  factory $OffersFeedCopyWith(OffersFeed value, $Res Function(OffersFeed) _then) = _$OffersFeedCopyWithImpl;
@useResult
$Res call({
 List<PromotionOffer> promotions, List<PublicCoupon> coupons
});




}
/// @nodoc
class _$OffersFeedCopyWithImpl<$Res>
    implements $OffersFeedCopyWith<$Res> {
  _$OffersFeedCopyWithImpl(this._self, this._then);

  final OffersFeed _self;
  final $Res Function(OffersFeed) _then;

/// Create a copy of OffersFeed
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? promotions = null,Object? coupons = null,}) {
  return _then(_self.copyWith(
promotions: null == promotions ? _self.promotions : promotions // ignore: cast_nullable_to_non_nullable
as List<PromotionOffer>,coupons: null == coupons ? _self.coupons : coupons // ignore: cast_nullable_to_non_nullable
as List<PublicCoupon>,
  ));
}

}


/// Adds pattern-matching-related methods to [OffersFeed].
extension OffersFeedPatterns on OffersFeed {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OffersFeed value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OffersFeed() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OffersFeed value)  $default,){
final _that = this;
switch (_that) {
case _OffersFeed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OffersFeed value)?  $default,){
final _that = this;
switch (_that) {
case _OffersFeed() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PromotionOffer> promotions,  List<PublicCoupon> coupons)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OffersFeed() when $default != null:
return $default(_that.promotions,_that.coupons);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PromotionOffer> promotions,  List<PublicCoupon> coupons)  $default,) {final _that = this;
switch (_that) {
case _OffersFeed():
return $default(_that.promotions,_that.coupons);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PromotionOffer> promotions,  List<PublicCoupon> coupons)?  $default,) {final _that = this;
switch (_that) {
case _OffersFeed() when $default != null:
return $default(_that.promotions,_that.coupons);case _:
  return null;

}
}

}

/// @nodoc


class _OffersFeed extends OffersFeed {
  const _OffersFeed({final  List<PromotionOffer> promotions = const <PromotionOffer>[], final  List<PublicCoupon> coupons = const <PublicCoupon>[]}): _promotions = promotions,_coupons = coupons,super._();
  

 final  List<PromotionOffer> _promotions;
@override@JsonKey() List<PromotionOffer> get promotions {
  if (_promotions is EqualUnmodifiableListView) return _promotions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_promotions);
}

 final  List<PublicCoupon> _coupons;
@override@JsonKey() List<PublicCoupon> get coupons {
  if (_coupons is EqualUnmodifiableListView) return _coupons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_coupons);
}


/// Create a copy of OffersFeed
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OffersFeedCopyWith<_OffersFeed> get copyWith => __$OffersFeedCopyWithImpl<_OffersFeed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OffersFeed&&const DeepCollectionEquality().equals(other._promotions, _promotions)&&const DeepCollectionEquality().equals(other._coupons, _coupons));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_promotions),const DeepCollectionEquality().hash(_coupons));

@override
String toString() {
  return 'OffersFeed(promotions: $promotions, coupons: $coupons)';
}


}

/// @nodoc
abstract mixin class _$OffersFeedCopyWith<$Res> implements $OffersFeedCopyWith<$Res> {
  factory _$OffersFeedCopyWith(_OffersFeed value, $Res Function(_OffersFeed) _then) = __$OffersFeedCopyWithImpl;
@override @useResult
$Res call({
 List<PromotionOffer> promotions, List<PublicCoupon> coupons
});




}
/// @nodoc
class __$OffersFeedCopyWithImpl<$Res>
    implements _$OffersFeedCopyWith<$Res> {
  __$OffersFeedCopyWithImpl(this._self, this._then);

  final _OffersFeed _self;
  final $Res Function(_OffersFeed) _then;

/// Create a copy of OffersFeed
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? promotions = null,Object? coupons = null,}) {
  return _then(_OffersFeed(
promotions: null == promotions ? _self._promotions : promotions // ignore: cast_nullable_to_non_nullable
as List<PromotionOffer>,coupons: null == coupons ? _self._coupons : coupons // ignore: cast_nullable_to_non_nullable
as List<PublicCoupon>,
  ));
}


}

// dart format on
