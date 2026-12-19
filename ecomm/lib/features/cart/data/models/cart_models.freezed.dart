// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cart_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CartProductModel {

 String get id; String get slug; String get name; Map<String, dynamic>? get category; String? get thumbnail;@JsonKey(fromJson: _moneyOrNull) double? get compareAtPrice; String? get tryonSlot;
/// Create a copy of CartProductModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartProductModelCopyWith<CartProductModel> get copyWith => _$CartProductModelCopyWithImpl<CartProductModel>(this as CartProductModel, _$identity);

  /// Serializes this CartProductModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartProductModel&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.category, category)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&(identical(other.compareAtPrice, compareAtPrice) || other.compareAtPrice == compareAtPrice)&&(identical(other.tryonSlot, tryonSlot) || other.tryonSlot == tryonSlot));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,name,const DeepCollectionEquality().hash(category),thumbnail,compareAtPrice,tryonSlot);

@override
String toString() {
  return 'CartProductModel(id: $id, slug: $slug, name: $name, category: $category, thumbnail: $thumbnail, compareAtPrice: $compareAtPrice, tryonSlot: $tryonSlot)';
}


}

/// @nodoc
abstract mixin class $CartProductModelCopyWith<$Res>  {
  factory $CartProductModelCopyWith(CartProductModel value, $Res Function(CartProductModel) _then) = _$CartProductModelCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String name, Map<String, dynamic>? category, String? thumbnail,@JsonKey(fromJson: _moneyOrNull) double? compareAtPrice, String? tryonSlot
});




}
/// @nodoc
class _$CartProductModelCopyWithImpl<$Res>
    implements $CartProductModelCopyWith<$Res> {
  _$CartProductModelCopyWithImpl(this._self, this._then);

  final CartProductModel _self;
  final $Res Function(CartProductModel) _then;

/// Create a copy of CartProductModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? category = freezed,Object? thumbnail = freezed,Object? compareAtPrice = freezed,Object? tryonSlot = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,compareAtPrice: freezed == compareAtPrice ? _self.compareAtPrice : compareAtPrice // ignore: cast_nullable_to_non_nullable
as double?,tryonSlot: freezed == tryonSlot ? _self.tryonSlot : tryonSlot // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CartProductModel].
extension CartProductModelPatterns on CartProductModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CartProductModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CartProductModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CartProductModel value)  $default,){
final _that = this;
switch (_that) {
case _CartProductModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CartProductModel value)?  $default,){
final _that = this;
switch (_that) {
case _CartProductModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  Map<String, dynamic>? category,  String? thumbnail, @JsonKey(fromJson: _moneyOrNull)  double? compareAtPrice,  String? tryonSlot)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CartProductModel() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.category,_that.thumbnail,_that.compareAtPrice,_that.tryonSlot);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  Map<String, dynamic>? category,  String? thumbnail, @JsonKey(fromJson: _moneyOrNull)  double? compareAtPrice,  String? tryonSlot)  $default,) {final _that = this;
switch (_that) {
case _CartProductModel():
return $default(_that.id,_that.slug,_that.name,_that.category,_that.thumbnail,_that.compareAtPrice,_that.tryonSlot);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String name,  Map<String, dynamic>? category,  String? thumbnail, @JsonKey(fromJson: _moneyOrNull)  double? compareAtPrice,  String? tryonSlot)?  $default,) {final _that = this;
switch (_that) {
case _CartProductModel() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.category,_that.thumbnail,_that.compareAtPrice,_that.tryonSlot);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _CartProductModel implements CartProductModel {
  const _CartProductModel({required this.id, required this.slug, required this.name, final  Map<String, dynamic>? category, this.thumbnail, @JsonKey(fromJson: _moneyOrNull) this.compareAtPrice, this.tryonSlot}): _category = category;
  factory _CartProductModel.fromJson(Map<String, dynamic> json) => _$CartProductModelFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String name;
 final  Map<String, dynamic>? _category;
@override Map<String, dynamic>? get category {
  final value = _category;
  if (value == null) return null;
  if (_category is EqualUnmodifiableMapView) return _category;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override final  String? thumbnail;
@override@JsonKey(fromJson: _moneyOrNull) final  double? compareAtPrice;
@override final  String? tryonSlot;

/// Create a copy of CartProductModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CartProductModelCopyWith<_CartProductModel> get copyWith => __$CartProductModelCopyWithImpl<_CartProductModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CartProductModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CartProductModel&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other._category, _category)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&(identical(other.compareAtPrice, compareAtPrice) || other.compareAtPrice == compareAtPrice)&&(identical(other.tryonSlot, tryonSlot) || other.tryonSlot == tryonSlot));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,name,const DeepCollectionEquality().hash(_category),thumbnail,compareAtPrice,tryonSlot);

@override
String toString() {
  return 'CartProductModel(id: $id, slug: $slug, name: $name, category: $category, thumbnail: $thumbnail, compareAtPrice: $compareAtPrice, tryonSlot: $tryonSlot)';
}


}

/// @nodoc
abstract mixin class _$CartProductModelCopyWith<$Res> implements $CartProductModelCopyWith<$Res> {
  factory _$CartProductModelCopyWith(_CartProductModel value, $Res Function(_CartProductModel) _then) = __$CartProductModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String name, Map<String, dynamic>? category, String? thumbnail,@JsonKey(fromJson: _moneyOrNull) double? compareAtPrice, String? tryonSlot
});




}
/// @nodoc
class __$CartProductModelCopyWithImpl<$Res>
    implements _$CartProductModelCopyWith<$Res> {
  __$CartProductModelCopyWithImpl(this._self, this._then);

  final _CartProductModel _self;
  final $Res Function(_CartProductModel) _then;

/// Create a copy of CartProductModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? category = freezed,Object? thumbnail = freezed,Object? compareAtPrice = freezed,Object? tryonSlot = freezed,}) {
  return _then(_CartProductModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self._category : category // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,compareAtPrice: freezed == compareAtPrice ? _self.compareAtPrice : compareAtPrice // ignore: cast_nullable_to_non_nullable
as double?,tryonSlot: freezed == tryonSlot ? _self.tryonSlot : tryonSlot // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$CartLineModel {

 String? get id; CartProductModel get product; int? get variantId; String? get size; String? get color; int get quantity; bool get selected;@JsonKey(fromJson: _money) double get unitPrice;@JsonKey(fromJson: _money) double get lineTotal; bool get priceChanged;@JsonKey(fromJson: _moneyOrNull) double? get previousPrice; String get status; int? get availableStock; int get maxQuantity; bool get isBackorder; int? get backorderLeadTime;
/// Create a copy of CartLineModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartLineModelCopyWith<CartLineModel> get copyWith => _$CartLineModelCopyWithImpl<CartLineModel>(this as CartLineModel, _$identity);

  /// Serializes this CartLineModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartLineModel&&(identical(other.id, id) || other.id == id)&&(identical(other.product, product) || other.product == product)&&(identical(other.variantId, variantId) || other.variantId == variantId)&&(identical(other.size, size) || other.size == size)&&(identical(other.color, color) || other.color == color)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.selected, selected) || other.selected == selected)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal)&&(identical(other.priceChanged, priceChanged) || other.priceChanged == priceChanged)&&(identical(other.previousPrice, previousPrice) || other.previousPrice == previousPrice)&&(identical(other.status, status) || other.status == status)&&(identical(other.availableStock, availableStock) || other.availableStock == availableStock)&&(identical(other.maxQuantity, maxQuantity) || other.maxQuantity == maxQuantity)&&(identical(other.isBackorder, isBackorder) || other.isBackorder == isBackorder)&&(identical(other.backorderLeadTime, backorderLeadTime) || other.backorderLeadTime == backorderLeadTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,product,variantId,size,color,quantity,selected,unitPrice,lineTotal,priceChanged,previousPrice,status,availableStock,maxQuantity,isBackorder,backorderLeadTime);

@override
String toString() {
  return 'CartLineModel(id: $id, product: $product, variantId: $variantId, size: $size, color: $color, quantity: $quantity, selected: $selected, unitPrice: $unitPrice, lineTotal: $lineTotal, priceChanged: $priceChanged, previousPrice: $previousPrice, status: $status, availableStock: $availableStock, maxQuantity: $maxQuantity, isBackorder: $isBackorder, backorderLeadTime: $backorderLeadTime)';
}


}

/// @nodoc
abstract mixin class $CartLineModelCopyWith<$Res>  {
  factory $CartLineModelCopyWith(CartLineModel value, $Res Function(CartLineModel) _then) = _$CartLineModelCopyWithImpl;
@useResult
$Res call({
 String? id, CartProductModel product, int? variantId, String? size, String? color, int quantity, bool selected,@JsonKey(fromJson: _money) double unitPrice,@JsonKey(fromJson: _money) double lineTotal, bool priceChanged,@JsonKey(fromJson: _moneyOrNull) double? previousPrice, String status, int? availableStock, int maxQuantity, bool isBackorder, int? backorderLeadTime
});


$CartProductModelCopyWith<$Res> get product;

}
/// @nodoc
class _$CartLineModelCopyWithImpl<$Res>
    implements $CartLineModelCopyWith<$Res> {
  _$CartLineModelCopyWithImpl(this._self, this._then);

  final CartLineModel _self;
  final $Res Function(CartLineModel) _then;

/// Create a copy of CartLineModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? product = null,Object? variantId = freezed,Object? size = freezed,Object? color = freezed,Object? quantity = null,Object? selected = null,Object? unitPrice = null,Object? lineTotal = null,Object? priceChanged = null,Object? previousPrice = freezed,Object? status = null,Object? availableStock = freezed,Object? maxQuantity = null,Object? isBackorder = null,Object? backorderLeadTime = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as CartProductModel,variantId: freezed == variantId ? _self.variantId : variantId // ignore: cast_nullable_to_non_nullable
as int?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as bool,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as double,priceChanged: null == priceChanged ? _self.priceChanged : priceChanged // ignore: cast_nullable_to_non_nullable
as bool,previousPrice: freezed == previousPrice ? _self.previousPrice : previousPrice // ignore: cast_nullable_to_non_nullable
as double?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,availableStock: freezed == availableStock ? _self.availableStock : availableStock // ignore: cast_nullable_to_non_nullable
as int?,maxQuantity: null == maxQuantity ? _self.maxQuantity : maxQuantity // ignore: cast_nullable_to_non_nullable
as int,isBackorder: null == isBackorder ? _self.isBackorder : isBackorder // ignore: cast_nullable_to_non_nullable
as bool,backorderLeadTime: freezed == backorderLeadTime ? _self.backorderLeadTime : backorderLeadTime // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of CartLineModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CartProductModelCopyWith<$Res> get product {
  
  return $CartProductModelCopyWith<$Res>(_self.product, (value) {
    return _then(_self.copyWith(product: value));
  });
}
}


/// Adds pattern-matching-related methods to [CartLineModel].
extension CartLineModelPatterns on CartLineModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CartLineModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CartLineModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CartLineModel value)  $default,){
final _that = this;
switch (_that) {
case _CartLineModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CartLineModel value)?  $default,){
final _that = this;
switch (_that) {
case _CartLineModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  CartProductModel product,  int? variantId,  String? size,  String? color,  int quantity,  bool selected, @JsonKey(fromJson: _money)  double unitPrice, @JsonKey(fromJson: _money)  double lineTotal,  bool priceChanged, @JsonKey(fromJson: _moneyOrNull)  double? previousPrice,  String status,  int? availableStock,  int maxQuantity,  bool isBackorder,  int? backorderLeadTime)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CartLineModel() when $default != null:
return $default(_that.id,_that.product,_that.variantId,_that.size,_that.color,_that.quantity,_that.selected,_that.unitPrice,_that.lineTotal,_that.priceChanged,_that.previousPrice,_that.status,_that.availableStock,_that.maxQuantity,_that.isBackorder,_that.backorderLeadTime);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  CartProductModel product,  int? variantId,  String? size,  String? color,  int quantity,  bool selected, @JsonKey(fromJson: _money)  double unitPrice, @JsonKey(fromJson: _money)  double lineTotal,  bool priceChanged, @JsonKey(fromJson: _moneyOrNull)  double? previousPrice,  String status,  int? availableStock,  int maxQuantity,  bool isBackorder,  int? backorderLeadTime)  $default,) {final _that = this;
switch (_that) {
case _CartLineModel():
return $default(_that.id,_that.product,_that.variantId,_that.size,_that.color,_that.quantity,_that.selected,_that.unitPrice,_that.lineTotal,_that.priceChanged,_that.previousPrice,_that.status,_that.availableStock,_that.maxQuantity,_that.isBackorder,_that.backorderLeadTime);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  CartProductModel product,  int? variantId,  String? size,  String? color,  int quantity,  bool selected, @JsonKey(fromJson: _money)  double unitPrice, @JsonKey(fromJson: _money)  double lineTotal,  bool priceChanged, @JsonKey(fromJson: _moneyOrNull)  double? previousPrice,  String status,  int? availableStock,  int maxQuantity,  bool isBackorder,  int? backorderLeadTime)?  $default,) {final _that = this;
switch (_that) {
case _CartLineModel() when $default != null:
return $default(_that.id,_that.product,_that.variantId,_that.size,_that.color,_that.quantity,_that.selected,_that.unitPrice,_that.lineTotal,_that.priceChanged,_that.previousPrice,_that.status,_that.availableStock,_that.maxQuantity,_that.isBackorder,_that.backorderLeadTime);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _CartLineModel extends CartLineModel {
  const _CartLineModel({this.id, required this.product, this.variantId, this.size, this.color, required this.quantity, this.selected = true, @JsonKey(fromJson: _money) required this.unitPrice, @JsonKey(fromJson: _money) required this.lineTotal, this.priceChanged = false, @JsonKey(fromJson: _moneyOrNull) this.previousPrice, this.status = 'available', this.availableStock, this.maxQuantity = 0, this.isBackorder = false, this.backorderLeadTime}): super._();
  factory _CartLineModel.fromJson(Map<String, dynamic> json) => _$CartLineModelFromJson(json);

@override final  String? id;
@override final  CartProductModel product;
@override final  int? variantId;
@override final  String? size;
@override final  String? color;
@override final  int quantity;
@override@JsonKey() final  bool selected;
@override@JsonKey(fromJson: _money) final  double unitPrice;
@override@JsonKey(fromJson: _money) final  double lineTotal;
@override@JsonKey() final  bool priceChanged;
@override@JsonKey(fromJson: _moneyOrNull) final  double? previousPrice;
@override@JsonKey() final  String status;
@override final  int? availableStock;
@override@JsonKey() final  int maxQuantity;
@override@JsonKey() final  bool isBackorder;
@override final  int? backorderLeadTime;

/// Create a copy of CartLineModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CartLineModelCopyWith<_CartLineModel> get copyWith => __$CartLineModelCopyWithImpl<_CartLineModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CartLineModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CartLineModel&&(identical(other.id, id) || other.id == id)&&(identical(other.product, product) || other.product == product)&&(identical(other.variantId, variantId) || other.variantId == variantId)&&(identical(other.size, size) || other.size == size)&&(identical(other.color, color) || other.color == color)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.selected, selected) || other.selected == selected)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal)&&(identical(other.priceChanged, priceChanged) || other.priceChanged == priceChanged)&&(identical(other.previousPrice, previousPrice) || other.previousPrice == previousPrice)&&(identical(other.status, status) || other.status == status)&&(identical(other.availableStock, availableStock) || other.availableStock == availableStock)&&(identical(other.maxQuantity, maxQuantity) || other.maxQuantity == maxQuantity)&&(identical(other.isBackorder, isBackorder) || other.isBackorder == isBackorder)&&(identical(other.backorderLeadTime, backorderLeadTime) || other.backorderLeadTime == backorderLeadTime));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,product,variantId,size,color,quantity,selected,unitPrice,lineTotal,priceChanged,previousPrice,status,availableStock,maxQuantity,isBackorder,backorderLeadTime);

@override
String toString() {
  return 'CartLineModel(id: $id, product: $product, variantId: $variantId, size: $size, color: $color, quantity: $quantity, selected: $selected, unitPrice: $unitPrice, lineTotal: $lineTotal, priceChanged: $priceChanged, previousPrice: $previousPrice, status: $status, availableStock: $availableStock, maxQuantity: $maxQuantity, isBackorder: $isBackorder, backorderLeadTime: $backorderLeadTime)';
}


}

/// @nodoc
abstract mixin class _$CartLineModelCopyWith<$Res> implements $CartLineModelCopyWith<$Res> {
  factory _$CartLineModelCopyWith(_CartLineModel value, $Res Function(_CartLineModel) _then) = __$CartLineModelCopyWithImpl;
@override @useResult
$Res call({
 String? id, CartProductModel product, int? variantId, String? size, String? color, int quantity, bool selected,@JsonKey(fromJson: _money) double unitPrice,@JsonKey(fromJson: _money) double lineTotal, bool priceChanged,@JsonKey(fromJson: _moneyOrNull) double? previousPrice, String status, int? availableStock, int maxQuantity, bool isBackorder, int? backorderLeadTime
});


@override $CartProductModelCopyWith<$Res> get product;

}
/// @nodoc
class __$CartLineModelCopyWithImpl<$Res>
    implements _$CartLineModelCopyWith<$Res> {
  __$CartLineModelCopyWithImpl(this._self, this._then);

  final _CartLineModel _self;
  final $Res Function(_CartLineModel) _then;

/// Create a copy of CartLineModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? product = null,Object? variantId = freezed,Object? size = freezed,Object? color = freezed,Object? quantity = null,Object? selected = null,Object? unitPrice = null,Object? lineTotal = null,Object? priceChanged = null,Object? previousPrice = freezed,Object? status = null,Object? availableStock = freezed,Object? maxQuantity = null,Object? isBackorder = null,Object? backorderLeadTime = freezed,}) {
  return _then(_CartLineModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as CartProductModel,variantId: freezed == variantId ? _self.variantId : variantId // ignore: cast_nullable_to_non_nullable
as int?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as bool,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as double,priceChanged: null == priceChanged ? _self.priceChanged : priceChanged // ignore: cast_nullable_to_non_nullable
as bool,previousPrice: freezed == previousPrice ? _self.previousPrice : previousPrice // ignore: cast_nullable_to_non_nullable
as double?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,availableStock: freezed == availableStock ? _self.availableStock : availableStock // ignore: cast_nullable_to_non_nullable
as int?,maxQuantity: null == maxQuantity ? _self.maxQuantity : maxQuantity // ignore: cast_nullable_to_non_nullable
as int,isBackorder: null == isBackorder ? _self.isBackorder : isBackorder // ignore: cast_nullable_to_non_nullable
as bool,backorderLeadTime: freezed == backorderLeadTime ? _self.backorderLeadTime : backorderLeadTime // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of CartLineModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CartProductModelCopyWith<$Res> get product {
  
  return $CartProductModelCopyWith<$Res>(_self.product, (value) {
    return _then(_self.copyWith(product: value));
  });
}
}


/// @nodoc
mixin _$CartSummaryModel {

 int get count; int get quantity; int get selectedCount;@JsonKey(fromJson: _money) double get subtotal;@JsonKey(fromJson: _money) double get savings;@JsonKey(fromJson: _money) double get discount;@JsonKey(fromJson: _money) double get total; String get currency; int get maxQtyPerOrder; bool get hasIssues; bool get canCheckout;
/// Create a copy of CartSummaryModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartSummaryModelCopyWith<CartSummaryModel> get copyWith => _$CartSummaryModelCopyWithImpl<CartSummaryModel>(this as CartSummaryModel, _$identity);

  /// Serializes this CartSummaryModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartSummaryModel&&(identical(other.count, count) || other.count == count)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.selectedCount, selectedCount) || other.selectedCount == selectedCount)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.savings, savings) || other.savings == savings)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.maxQtyPerOrder, maxQtyPerOrder) || other.maxQtyPerOrder == maxQtyPerOrder)&&(identical(other.hasIssues, hasIssues) || other.hasIssues == hasIssues)&&(identical(other.canCheckout, canCheckout) || other.canCheckout == canCheckout));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,count,quantity,selectedCount,subtotal,savings,discount,total,currency,maxQtyPerOrder,hasIssues,canCheckout);

@override
String toString() {
  return 'CartSummaryModel(count: $count, quantity: $quantity, selectedCount: $selectedCount, subtotal: $subtotal, savings: $savings, discount: $discount, total: $total, currency: $currency, maxQtyPerOrder: $maxQtyPerOrder, hasIssues: $hasIssues, canCheckout: $canCheckout)';
}


}

/// @nodoc
abstract mixin class $CartSummaryModelCopyWith<$Res>  {
  factory $CartSummaryModelCopyWith(CartSummaryModel value, $Res Function(CartSummaryModel) _then) = _$CartSummaryModelCopyWithImpl;
@useResult
$Res call({
 int count, int quantity, int selectedCount,@JsonKey(fromJson: _money) double subtotal,@JsonKey(fromJson: _money) double savings,@JsonKey(fromJson: _money) double discount,@JsonKey(fromJson: _money) double total, String currency, int maxQtyPerOrder, bool hasIssues, bool canCheckout
});




}
/// @nodoc
class _$CartSummaryModelCopyWithImpl<$Res>
    implements $CartSummaryModelCopyWith<$Res> {
  _$CartSummaryModelCopyWithImpl(this._self, this._then);

  final CartSummaryModel _self;
  final $Res Function(CartSummaryModel) _then;

/// Create a copy of CartSummaryModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? count = null,Object? quantity = null,Object? selectedCount = null,Object? subtotal = null,Object? savings = null,Object? discount = null,Object? total = null,Object? currency = null,Object? maxQtyPerOrder = null,Object? hasIssues = null,Object? canCheckout = null,}) {
  return _then(_self.copyWith(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,selectedCount: null == selectedCount ? _self.selectedCount : selectedCount // ignore: cast_nullable_to_non_nullable
as int,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as double,savings: null == savings ? _self.savings : savings // ignore: cast_nullable_to_non_nullable
as double,discount: null == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as double,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,maxQtyPerOrder: null == maxQtyPerOrder ? _self.maxQtyPerOrder : maxQtyPerOrder // ignore: cast_nullable_to_non_nullable
as int,hasIssues: null == hasIssues ? _self.hasIssues : hasIssues // ignore: cast_nullable_to_non_nullable
as bool,canCheckout: null == canCheckout ? _self.canCheckout : canCheckout // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CartSummaryModel].
extension CartSummaryModelPatterns on CartSummaryModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CartSummaryModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CartSummaryModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CartSummaryModel value)  $default,){
final _that = this;
switch (_that) {
case _CartSummaryModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CartSummaryModel value)?  $default,){
final _that = this;
switch (_that) {
case _CartSummaryModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int count,  int quantity,  int selectedCount, @JsonKey(fromJson: _money)  double subtotal, @JsonKey(fromJson: _money)  double savings, @JsonKey(fromJson: _money)  double discount, @JsonKey(fromJson: _money)  double total,  String currency,  int maxQtyPerOrder,  bool hasIssues,  bool canCheckout)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CartSummaryModel() when $default != null:
return $default(_that.count,_that.quantity,_that.selectedCount,_that.subtotal,_that.savings,_that.discount,_that.total,_that.currency,_that.maxQtyPerOrder,_that.hasIssues,_that.canCheckout);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int count,  int quantity,  int selectedCount, @JsonKey(fromJson: _money)  double subtotal, @JsonKey(fromJson: _money)  double savings, @JsonKey(fromJson: _money)  double discount, @JsonKey(fromJson: _money)  double total,  String currency,  int maxQtyPerOrder,  bool hasIssues,  bool canCheckout)  $default,) {final _that = this;
switch (_that) {
case _CartSummaryModel():
return $default(_that.count,_that.quantity,_that.selectedCount,_that.subtotal,_that.savings,_that.discount,_that.total,_that.currency,_that.maxQtyPerOrder,_that.hasIssues,_that.canCheckout);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int count,  int quantity,  int selectedCount, @JsonKey(fromJson: _money)  double subtotal, @JsonKey(fromJson: _money)  double savings, @JsonKey(fromJson: _money)  double discount, @JsonKey(fromJson: _money)  double total,  String currency,  int maxQtyPerOrder,  bool hasIssues,  bool canCheckout)?  $default,) {final _that = this;
switch (_that) {
case _CartSummaryModel() when $default != null:
return $default(_that.count,_that.quantity,_that.selectedCount,_that.subtotal,_that.savings,_that.discount,_that.total,_that.currency,_that.maxQtyPerOrder,_that.hasIssues,_that.canCheckout);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _CartSummaryModel extends CartSummaryModel {
  const _CartSummaryModel({this.count = 0, this.quantity = 0, this.selectedCount = 0, @JsonKey(fromJson: _money) this.subtotal = 0, @JsonKey(fromJson: _money) this.savings = 0, @JsonKey(fromJson: _money) this.discount = 0, @JsonKey(fromJson: _money) this.total = 0, this.currency = 'DZD', this.maxQtyPerOrder = 10, this.hasIssues = false, this.canCheckout = false}): super._();
  factory _CartSummaryModel.fromJson(Map<String, dynamic> json) => _$CartSummaryModelFromJson(json);

@override@JsonKey() final  int count;
@override@JsonKey() final  int quantity;
@override@JsonKey() final  int selectedCount;
@override@JsonKey(fromJson: _money) final  double subtotal;
@override@JsonKey(fromJson: _money) final  double savings;
@override@JsonKey(fromJson: _money) final  double discount;
@override@JsonKey(fromJson: _money) final  double total;
@override@JsonKey() final  String currency;
@override@JsonKey() final  int maxQtyPerOrder;
@override@JsonKey() final  bool hasIssues;
@override@JsonKey() final  bool canCheckout;

/// Create a copy of CartSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CartSummaryModelCopyWith<_CartSummaryModel> get copyWith => __$CartSummaryModelCopyWithImpl<_CartSummaryModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CartSummaryModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CartSummaryModel&&(identical(other.count, count) || other.count == count)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.selectedCount, selectedCount) || other.selectedCount == selectedCount)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.savings, savings) || other.savings == savings)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.maxQtyPerOrder, maxQtyPerOrder) || other.maxQtyPerOrder == maxQtyPerOrder)&&(identical(other.hasIssues, hasIssues) || other.hasIssues == hasIssues)&&(identical(other.canCheckout, canCheckout) || other.canCheckout == canCheckout));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,count,quantity,selectedCount,subtotal,savings,discount,total,currency,maxQtyPerOrder,hasIssues,canCheckout);

@override
String toString() {
  return 'CartSummaryModel(count: $count, quantity: $quantity, selectedCount: $selectedCount, subtotal: $subtotal, savings: $savings, discount: $discount, total: $total, currency: $currency, maxQtyPerOrder: $maxQtyPerOrder, hasIssues: $hasIssues, canCheckout: $canCheckout)';
}


}

/// @nodoc
abstract mixin class _$CartSummaryModelCopyWith<$Res> implements $CartSummaryModelCopyWith<$Res> {
  factory _$CartSummaryModelCopyWith(_CartSummaryModel value, $Res Function(_CartSummaryModel) _then) = __$CartSummaryModelCopyWithImpl;
@override @useResult
$Res call({
 int count, int quantity, int selectedCount,@JsonKey(fromJson: _money) double subtotal,@JsonKey(fromJson: _money) double savings,@JsonKey(fromJson: _money) double discount,@JsonKey(fromJson: _money) double total, String currency, int maxQtyPerOrder, bool hasIssues, bool canCheckout
});




}
/// @nodoc
class __$CartSummaryModelCopyWithImpl<$Res>
    implements _$CartSummaryModelCopyWith<$Res> {
  __$CartSummaryModelCopyWithImpl(this._self, this._then);

  final _CartSummaryModel _self;
  final $Res Function(_CartSummaryModel) _then;

/// Create a copy of CartSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? count = null,Object? quantity = null,Object? selectedCount = null,Object? subtotal = null,Object? savings = null,Object? discount = null,Object? total = null,Object? currency = null,Object? maxQtyPerOrder = null,Object? hasIssues = null,Object? canCheckout = null,}) {
  return _then(_CartSummaryModel(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,selectedCount: null == selectedCount ? _self.selectedCount : selectedCount // ignore: cast_nullable_to_non_nullable
as int,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as double,savings: null == savings ? _self.savings : savings // ignore: cast_nullable_to_non_nullable
as double,discount: null == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as double,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,maxQtyPerOrder: null == maxQtyPerOrder ? _self.maxQtyPerOrder : maxQtyPerOrder // ignore: cast_nullable_to_non_nullable
as int,hasIssues: null == hasIssues ? _self.hasIssues : hasIssues // ignore: cast_nullable_to_non_nullable
as bool,canCheckout: null == canCheckout ? _self.canCheckout : canCheckout // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$CartModel {

 List<CartLineModel> get items; CartSummaryModel get summary;
/// Create a copy of CartModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartModelCopyWith<CartModel> get copyWith => _$CartModelCopyWithImpl<CartModel>(this as CartModel, _$identity);

  /// Serializes this CartModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartModel&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.summary, summary) || other.summary == summary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),summary);

@override
String toString() {
  return 'CartModel(items: $items, summary: $summary)';
}


}

/// @nodoc
abstract mixin class $CartModelCopyWith<$Res>  {
  factory $CartModelCopyWith(CartModel value, $Res Function(CartModel) _then) = _$CartModelCopyWithImpl;
@useResult
$Res call({
 List<CartLineModel> items, CartSummaryModel summary
});


$CartSummaryModelCopyWith<$Res> get summary;

}
/// @nodoc
class _$CartModelCopyWithImpl<$Res>
    implements $CartModelCopyWith<$Res> {
  _$CartModelCopyWithImpl(this._self, this._then);

  final CartModel _self;
  final $Res Function(CartModel) _then;

/// Create a copy of CartModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? summary = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CartLineModel>,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as CartSummaryModel,
  ));
}
/// Create a copy of CartModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CartSummaryModelCopyWith<$Res> get summary {
  
  return $CartSummaryModelCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [CartModel].
extension CartModelPatterns on CartModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CartModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CartModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CartModel value)  $default,){
final _that = this;
switch (_that) {
case _CartModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CartModel value)?  $default,){
final _that = this;
switch (_that) {
case _CartModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CartLineModel> items,  CartSummaryModel summary)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CartModel() when $default != null:
return $default(_that.items,_that.summary);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CartLineModel> items,  CartSummaryModel summary)  $default,) {final _that = this;
switch (_that) {
case _CartModel():
return $default(_that.items,_that.summary);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CartLineModel> items,  CartSummaryModel summary)?  $default,) {final _that = this;
switch (_that) {
case _CartModel() when $default != null:
return $default(_that.items,_that.summary);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CartModel extends CartModel {
  const _CartModel({final  List<CartLineModel> items = const <CartLineModel>[], this.summary = const CartSummaryModel()}): _items = items,super._();
  factory _CartModel.fromJson(Map<String, dynamic> json) => _$CartModelFromJson(json);

 final  List<CartLineModel> _items;
@override@JsonKey() List<CartLineModel> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey() final  CartSummaryModel summary;

/// Create a copy of CartModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CartModelCopyWith<_CartModel> get copyWith => __$CartModelCopyWithImpl<_CartModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CartModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CartModel&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.summary, summary) || other.summary == summary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),summary);

@override
String toString() {
  return 'CartModel(items: $items, summary: $summary)';
}


}

/// @nodoc
abstract mixin class _$CartModelCopyWith<$Res> implements $CartModelCopyWith<$Res> {
  factory _$CartModelCopyWith(_CartModel value, $Res Function(_CartModel) _then) = __$CartModelCopyWithImpl;
@override @useResult
$Res call({
 List<CartLineModel> items, CartSummaryModel summary
});


@override $CartSummaryModelCopyWith<$Res> get summary;

}
/// @nodoc
class __$CartModelCopyWithImpl<$Res>
    implements _$CartModelCopyWith<$Res> {
  __$CartModelCopyWithImpl(this._self, this._then);

  final _CartModel _self;
  final $Res Function(_CartModel) _then;

/// Create a copy of CartModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? summary = null,}) {
  return _then(_CartModel(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CartLineModel>,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as CartSummaryModel,
  ));
}

/// Create a copy of CartModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CartSummaryModelCopyWith<$Res> get summary {
  
  return $CartSummaryModelCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

// dart format on
