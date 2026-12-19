// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cart_entities.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CartLine {

/// Identifiant serveur ; `null` pour le panier local d'un invité.
 String? get id; String get productId; String get slug; String get name; String? get categoryName; String? get thumbnailUrl; double? get compareAtPrice; int? get variantId; String? get size; String? get color; int get quantity; bool get selected; double get unitPrice; double get lineTotal; bool get priceChanged; double? get previousPrice; CartLineStatus get status;/// `null` : pas de limite de stock (précommande).
 int? get availableStock; int get maxQuantity; bool get isBackorder; int? get backorderLeadTime;/// Type de pièce pour l'essayage virtuel (`top`, `bottom`...), `null` si
/// l'article ne peut pas être essayé sur le mannequin (Module 15).
 String? get tryonSlot;
/// Create a copy of CartLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartLineCopyWith<CartLine> get copyWith => _$CartLineCopyWithImpl<CartLine>(this as CartLine, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartLine&&(identical(other.id, id) || other.id == id)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.compareAtPrice, compareAtPrice) || other.compareAtPrice == compareAtPrice)&&(identical(other.variantId, variantId) || other.variantId == variantId)&&(identical(other.size, size) || other.size == size)&&(identical(other.color, color) || other.color == color)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.selected, selected) || other.selected == selected)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal)&&(identical(other.priceChanged, priceChanged) || other.priceChanged == priceChanged)&&(identical(other.previousPrice, previousPrice) || other.previousPrice == previousPrice)&&(identical(other.status, status) || other.status == status)&&(identical(other.availableStock, availableStock) || other.availableStock == availableStock)&&(identical(other.maxQuantity, maxQuantity) || other.maxQuantity == maxQuantity)&&(identical(other.isBackorder, isBackorder) || other.isBackorder == isBackorder)&&(identical(other.backorderLeadTime, backorderLeadTime) || other.backorderLeadTime == backorderLeadTime)&&(identical(other.tryonSlot, tryonSlot) || other.tryonSlot == tryonSlot));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,productId,slug,name,categoryName,thumbnailUrl,compareAtPrice,variantId,size,color,quantity,selected,unitPrice,lineTotal,priceChanged,previousPrice,status,availableStock,maxQuantity,isBackorder,backorderLeadTime,tryonSlot]);

@override
String toString() {
  return 'CartLine(id: $id, productId: $productId, slug: $slug, name: $name, categoryName: $categoryName, thumbnailUrl: $thumbnailUrl, compareAtPrice: $compareAtPrice, variantId: $variantId, size: $size, color: $color, quantity: $quantity, selected: $selected, unitPrice: $unitPrice, lineTotal: $lineTotal, priceChanged: $priceChanged, previousPrice: $previousPrice, status: $status, availableStock: $availableStock, maxQuantity: $maxQuantity, isBackorder: $isBackorder, backorderLeadTime: $backorderLeadTime, tryonSlot: $tryonSlot)';
}


}

/// @nodoc
abstract mixin class $CartLineCopyWith<$Res>  {
  factory $CartLineCopyWith(CartLine value, $Res Function(CartLine) _then) = _$CartLineCopyWithImpl;
@useResult
$Res call({
 String? id, String productId, String slug, String name, String? categoryName, String? thumbnailUrl, double? compareAtPrice, int? variantId, String? size, String? color, int quantity, bool selected, double unitPrice, double lineTotal, bool priceChanged, double? previousPrice, CartLineStatus status, int? availableStock, int maxQuantity, bool isBackorder, int? backorderLeadTime, String? tryonSlot
});




}
/// @nodoc
class _$CartLineCopyWithImpl<$Res>
    implements $CartLineCopyWith<$Res> {
  _$CartLineCopyWithImpl(this._self, this._then);

  final CartLine _self;
  final $Res Function(CartLine) _then;

/// Create a copy of CartLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? productId = null,Object? slug = null,Object? name = null,Object? categoryName = freezed,Object? thumbnailUrl = freezed,Object? compareAtPrice = freezed,Object? variantId = freezed,Object? size = freezed,Object? color = freezed,Object? quantity = null,Object? selected = null,Object? unitPrice = null,Object? lineTotal = null,Object? priceChanged = null,Object? previousPrice = freezed,Object? status = null,Object? availableStock = freezed,Object? maxQuantity = null,Object? isBackorder = null,Object? backorderLeadTime = freezed,Object? tryonSlot = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,compareAtPrice: freezed == compareAtPrice ? _self.compareAtPrice : compareAtPrice // ignore: cast_nullable_to_non_nullable
as double?,variantId: freezed == variantId ? _self.variantId : variantId // ignore: cast_nullable_to_non_nullable
as int?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as bool,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as double,priceChanged: null == priceChanged ? _self.priceChanged : priceChanged // ignore: cast_nullable_to_non_nullable
as bool,previousPrice: freezed == previousPrice ? _self.previousPrice : previousPrice // ignore: cast_nullable_to_non_nullable
as double?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CartLineStatus,availableStock: freezed == availableStock ? _self.availableStock : availableStock // ignore: cast_nullable_to_non_nullable
as int?,maxQuantity: null == maxQuantity ? _self.maxQuantity : maxQuantity // ignore: cast_nullable_to_non_nullable
as int,isBackorder: null == isBackorder ? _self.isBackorder : isBackorder // ignore: cast_nullable_to_non_nullable
as bool,backorderLeadTime: freezed == backorderLeadTime ? _self.backorderLeadTime : backorderLeadTime // ignore: cast_nullable_to_non_nullable
as int?,tryonSlot: freezed == tryonSlot ? _self.tryonSlot : tryonSlot // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CartLine].
extension CartLinePatterns on CartLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CartLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CartLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CartLine value)  $default,){
final _that = this;
switch (_that) {
case _CartLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CartLine value)?  $default,){
final _that = this;
switch (_that) {
case _CartLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String productId,  String slug,  String name,  String? categoryName,  String? thumbnailUrl,  double? compareAtPrice,  int? variantId,  String? size,  String? color,  int quantity,  bool selected,  double unitPrice,  double lineTotal,  bool priceChanged,  double? previousPrice,  CartLineStatus status,  int? availableStock,  int maxQuantity,  bool isBackorder,  int? backorderLeadTime,  String? tryonSlot)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CartLine() when $default != null:
return $default(_that.id,_that.productId,_that.slug,_that.name,_that.categoryName,_that.thumbnailUrl,_that.compareAtPrice,_that.variantId,_that.size,_that.color,_that.quantity,_that.selected,_that.unitPrice,_that.lineTotal,_that.priceChanged,_that.previousPrice,_that.status,_that.availableStock,_that.maxQuantity,_that.isBackorder,_that.backorderLeadTime,_that.tryonSlot);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String productId,  String slug,  String name,  String? categoryName,  String? thumbnailUrl,  double? compareAtPrice,  int? variantId,  String? size,  String? color,  int quantity,  bool selected,  double unitPrice,  double lineTotal,  bool priceChanged,  double? previousPrice,  CartLineStatus status,  int? availableStock,  int maxQuantity,  bool isBackorder,  int? backorderLeadTime,  String? tryonSlot)  $default,) {final _that = this;
switch (_that) {
case _CartLine():
return $default(_that.id,_that.productId,_that.slug,_that.name,_that.categoryName,_that.thumbnailUrl,_that.compareAtPrice,_that.variantId,_that.size,_that.color,_that.quantity,_that.selected,_that.unitPrice,_that.lineTotal,_that.priceChanged,_that.previousPrice,_that.status,_that.availableStock,_that.maxQuantity,_that.isBackorder,_that.backorderLeadTime,_that.tryonSlot);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String productId,  String slug,  String name,  String? categoryName,  String? thumbnailUrl,  double? compareAtPrice,  int? variantId,  String? size,  String? color,  int quantity,  bool selected,  double unitPrice,  double lineTotal,  bool priceChanged,  double? previousPrice,  CartLineStatus status,  int? availableStock,  int maxQuantity,  bool isBackorder,  int? backorderLeadTime,  String? tryonSlot)?  $default,) {final _that = this;
switch (_that) {
case _CartLine() when $default != null:
return $default(_that.id,_that.productId,_that.slug,_that.name,_that.categoryName,_that.thumbnailUrl,_that.compareAtPrice,_that.variantId,_that.size,_that.color,_that.quantity,_that.selected,_that.unitPrice,_that.lineTotal,_that.priceChanged,_that.previousPrice,_that.status,_that.availableStock,_that.maxQuantity,_that.isBackorder,_that.backorderLeadTime,_that.tryonSlot);case _:
  return null;

}
}

}

/// @nodoc


class _CartLine extends CartLine {
  const _CartLine({this.id, required this.productId, required this.slug, required this.name, this.categoryName, this.thumbnailUrl, this.compareAtPrice, this.variantId, this.size, this.color, required this.quantity, this.selected = true, required this.unitPrice, required this.lineTotal, this.priceChanged = false, this.previousPrice, this.status = CartLineStatus.available, this.availableStock, required this.maxQuantity, this.isBackorder = false, this.backorderLeadTime, this.tryonSlot}): super._();
  

/// Identifiant serveur ; `null` pour le panier local d'un invité.
@override final  String? id;
@override final  String productId;
@override final  String slug;
@override final  String name;
@override final  String? categoryName;
@override final  String? thumbnailUrl;
@override final  double? compareAtPrice;
@override final  int? variantId;
@override final  String? size;
@override final  String? color;
@override final  int quantity;
@override@JsonKey() final  bool selected;
@override final  double unitPrice;
@override final  double lineTotal;
@override@JsonKey() final  bool priceChanged;
@override final  double? previousPrice;
@override@JsonKey() final  CartLineStatus status;
/// `null` : pas de limite de stock (précommande).
@override final  int? availableStock;
@override final  int maxQuantity;
@override@JsonKey() final  bool isBackorder;
@override final  int? backorderLeadTime;
/// Type de pièce pour l'essayage virtuel (`top`, `bottom`...), `null` si
/// l'article ne peut pas être essayé sur le mannequin (Module 15).
@override final  String? tryonSlot;

/// Create a copy of CartLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CartLineCopyWith<_CartLine> get copyWith => __$CartLineCopyWithImpl<_CartLine>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CartLine&&(identical(other.id, id) || other.id == id)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.compareAtPrice, compareAtPrice) || other.compareAtPrice == compareAtPrice)&&(identical(other.variantId, variantId) || other.variantId == variantId)&&(identical(other.size, size) || other.size == size)&&(identical(other.color, color) || other.color == color)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.selected, selected) || other.selected == selected)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal)&&(identical(other.priceChanged, priceChanged) || other.priceChanged == priceChanged)&&(identical(other.previousPrice, previousPrice) || other.previousPrice == previousPrice)&&(identical(other.status, status) || other.status == status)&&(identical(other.availableStock, availableStock) || other.availableStock == availableStock)&&(identical(other.maxQuantity, maxQuantity) || other.maxQuantity == maxQuantity)&&(identical(other.isBackorder, isBackorder) || other.isBackorder == isBackorder)&&(identical(other.backorderLeadTime, backorderLeadTime) || other.backorderLeadTime == backorderLeadTime)&&(identical(other.tryonSlot, tryonSlot) || other.tryonSlot == tryonSlot));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,productId,slug,name,categoryName,thumbnailUrl,compareAtPrice,variantId,size,color,quantity,selected,unitPrice,lineTotal,priceChanged,previousPrice,status,availableStock,maxQuantity,isBackorder,backorderLeadTime,tryonSlot]);

@override
String toString() {
  return 'CartLine(id: $id, productId: $productId, slug: $slug, name: $name, categoryName: $categoryName, thumbnailUrl: $thumbnailUrl, compareAtPrice: $compareAtPrice, variantId: $variantId, size: $size, color: $color, quantity: $quantity, selected: $selected, unitPrice: $unitPrice, lineTotal: $lineTotal, priceChanged: $priceChanged, previousPrice: $previousPrice, status: $status, availableStock: $availableStock, maxQuantity: $maxQuantity, isBackorder: $isBackorder, backorderLeadTime: $backorderLeadTime, tryonSlot: $tryonSlot)';
}


}

/// @nodoc
abstract mixin class _$CartLineCopyWith<$Res> implements $CartLineCopyWith<$Res> {
  factory _$CartLineCopyWith(_CartLine value, $Res Function(_CartLine) _then) = __$CartLineCopyWithImpl;
@override @useResult
$Res call({
 String? id, String productId, String slug, String name, String? categoryName, String? thumbnailUrl, double? compareAtPrice, int? variantId, String? size, String? color, int quantity, bool selected, double unitPrice, double lineTotal, bool priceChanged, double? previousPrice, CartLineStatus status, int? availableStock, int maxQuantity, bool isBackorder, int? backorderLeadTime, String? tryonSlot
});




}
/// @nodoc
class __$CartLineCopyWithImpl<$Res>
    implements _$CartLineCopyWith<$Res> {
  __$CartLineCopyWithImpl(this._self, this._then);

  final _CartLine _self;
  final $Res Function(_CartLine) _then;

/// Create a copy of CartLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? productId = null,Object? slug = null,Object? name = null,Object? categoryName = freezed,Object? thumbnailUrl = freezed,Object? compareAtPrice = freezed,Object? variantId = freezed,Object? size = freezed,Object? color = freezed,Object? quantity = null,Object? selected = null,Object? unitPrice = null,Object? lineTotal = null,Object? priceChanged = null,Object? previousPrice = freezed,Object? status = null,Object? availableStock = freezed,Object? maxQuantity = null,Object? isBackorder = null,Object? backorderLeadTime = freezed,Object? tryonSlot = freezed,}) {
  return _then(_CartLine(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,compareAtPrice: freezed == compareAtPrice ? _self.compareAtPrice : compareAtPrice // ignore: cast_nullable_to_non_nullable
as double?,variantId: freezed == variantId ? _self.variantId : variantId // ignore: cast_nullable_to_non_nullable
as int?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as bool,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as double,priceChanged: null == priceChanged ? _self.priceChanged : priceChanged // ignore: cast_nullable_to_non_nullable
as bool,previousPrice: freezed == previousPrice ? _self.previousPrice : previousPrice // ignore: cast_nullable_to_non_nullable
as double?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CartLineStatus,availableStock: freezed == availableStock ? _self.availableStock : availableStock // ignore: cast_nullable_to_non_nullable
as int?,maxQuantity: null == maxQuantity ? _self.maxQuantity : maxQuantity // ignore: cast_nullable_to_non_nullable
as int,isBackorder: null == isBackorder ? _self.isBackorder : isBackorder // ignore: cast_nullable_to_non_nullable
as bool,backorderLeadTime: freezed == backorderLeadTime ? _self.backorderLeadTime : backorderLeadTime // ignore: cast_nullable_to_non_nullable
as int?,tryonSlot: freezed == tryonSlot ? _self.tryonSlot : tryonSlot // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$CartSummary {

/// Nombre de lignes (« Panier (n) », badge de la bottom nav).
 int get count; int get quantity;/// Lignes cochées (« Commander (n) »).
 int get selectedCount; double get subtotal; double get savings; double get discount; double get total; String get currency; int get maxQtyPerOrder; bool get hasIssues; bool get canCheckout;
/// Create a copy of CartSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartSummaryCopyWith<CartSummary> get copyWith => _$CartSummaryCopyWithImpl<CartSummary>(this as CartSummary, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartSummary&&(identical(other.count, count) || other.count == count)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.selectedCount, selectedCount) || other.selectedCount == selectedCount)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.savings, savings) || other.savings == savings)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.maxQtyPerOrder, maxQtyPerOrder) || other.maxQtyPerOrder == maxQtyPerOrder)&&(identical(other.hasIssues, hasIssues) || other.hasIssues == hasIssues)&&(identical(other.canCheckout, canCheckout) || other.canCheckout == canCheckout));
}


@override
int get hashCode => Object.hash(runtimeType,count,quantity,selectedCount,subtotal,savings,discount,total,currency,maxQtyPerOrder,hasIssues,canCheckout);

@override
String toString() {
  return 'CartSummary(count: $count, quantity: $quantity, selectedCount: $selectedCount, subtotal: $subtotal, savings: $savings, discount: $discount, total: $total, currency: $currency, maxQtyPerOrder: $maxQtyPerOrder, hasIssues: $hasIssues, canCheckout: $canCheckout)';
}


}

/// @nodoc
abstract mixin class $CartSummaryCopyWith<$Res>  {
  factory $CartSummaryCopyWith(CartSummary value, $Res Function(CartSummary) _then) = _$CartSummaryCopyWithImpl;
@useResult
$Res call({
 int count, int quantity, int selectedCount, double subtotal, double savings, double discount, double total, String currency, int maxQtyPerOrder, bool hasIssues, bool canCheckout
});




}
/// @nodoc
class _$CartSummaryCopyWithImpl<$Res>
    implements $CartSummaryCopyWith<$Res> {
  _$CartSummaryCopyWithImpl(this._self, this._then);

  final CartSummary _self;
  final $Res Function(CartSummary) _then;

/// Create a copy of CartSummary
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


/// Adds pattern-matching-related methods to [CartSummary].
extension CartSummaryPatterns on CartSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CartSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CartSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CartSummary value)  $default,){
final _that = this;
switch (_that) {
case _CartSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CartSummary value)?  $default,){
final _that = this;
switch (_that) {
case _CartSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int count,  int quantity,  int selectedCount,  double subtotal,  double savings,  double discount,  double total,  String currency,  int maxQtyPerOrder,  bool hasIssues,  bool canCheckout)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CartSummary() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int count,  int quantity,  int selectedCount,  double subtotal,  double savings,  double discount,  double total,  String currency,  int maxQtyPerOrder,  bool hasIssues,  bool canCheckout)  $default,) {final _that = this;
switch (_that) {
case _CartSummary():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int count,  int quantity,  int selectedCount,  double subtotal,  double savings,  double discount,  double total,  String currency,  int maxQtyPerOrder,  bool hasIssues,  bool canCheckout)?  $default,) {final _that = this;
switch (_that) {
case _CartSummary() when $default != null:
return $default(_that.count,_that.quantity,_that.selectedCount,_that.subtotal,_that.savings,_that.discount,_that.total,_that.currency,_that.maxQtyPerOrder,_that.hasIssues,_that.canCheckout);case _:
  return null;

}
}

}

/// @nodoc


class _CartSummary implements CartSummary {
  const _CartSummary({this.count = 0, this.quantity = 0, this.selectedCount = 0, this.subtotal = 0, this.savings = 0, this.discount = 0, this.total = 0, this.currency = 'DZD', this.maxQtyPerOrder = 10, this.hasIssues = false, this.canCheckout = false});
  

/// Nombre de lignes (« Panier (n) », badge de la bottom nav).
@override@JsonKey() final  int count;
@override@JsonKey() final  int quantity;
/// Lignes cochées (« Commander (n) »).
@override@JsonKey() final  int selectedCount;
@override@JsonKey() final  double subtotal;
@override@JsonKey() final  double savings;
@override@JsonKey() final  double discount;
@override@JsonKey() final  double total;
@override@JsonKey() final  String currency;
@override@JsonKey() final  int maxQtyPerOrder;
@override@JsonKey() final  bool hasIssues;
@override@JsonKey() final  bool canCheckout;

/// Create a copy of CartSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CartSummaryCopyWith<_CartSummary> get copyWith => __$CartSummaryCopyWithImpl<_CartSummary>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CartSummary&&(identical(other.count, count) || other.count == count)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.selectedCount, selectedCount) || other.selectedCount == selectedCount)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.savings, savings) || other.savings == savings)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.maxQtyPerOrder, maxQtyPerOrder) || other.maxQtyPerOrder == maxQtyPerOrder)&&(identical(other.hasIssues, hasIssues) || other.hasIssues == hasIssues)&&(identical(other.canCheckout, canCheckout) || other.canCheckout == canCheckout));
}


@override
int get hashCode => Object.hash(runtimeType,count,quantity,selectedCount,subtotal,savings,discount,total,currency,maxQtyPerOrder,hasIssues,canCheckout);

@override
String toString() {
  return 'CartSummary(count: $count, quantity: $quantity, selectedCount: $selectedCount, subtotal: $subtotal, savings: $savings, discount: $discount, total: $total, currency: $currency, maxQtyPerOrder: $maxQtyPerOrder, hasIssues: $hasIssues, canCheckout: $canCheckout)';
}


}

/// @nodoc
abstract mixin class _$CartSummaryCopyWith<$Res> implements $CartSummaryCopyWith<$Res> {
  factory _$CartSummaryCopyWith(_CartSummary value, $Res Function(_CartSummary) _then) = __$CartSummaryCopyWithImpl;
@override @useResult
$Res call({
 int count, int quantity, int selectedCount, double subtotal, double savings, double discount, double total, String currency, int maxQtyPerOrder, bool hasIssues, bool canCheckout
});




}
/// @nodoc
class __$CartSummaryCopyWithImpl<$Res>
    implements _$CartSummaryCopyWith<$Res> {
  __$CartSummaryCopyWithImpl(this._self, this._then);

  final _CartSummary _self;
  final $Res Function(_CartSummary) _then;

/// Create a copy of CartSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? count = null,Object? quantity = null,Object? selectedCount = null,Object? subtotal = null,Object? savings = null,Object? discount = null,Object? total = null,Object? currency = null,Object? maxQtyPerOrder = null,Object? hasIssues = null,Object? canCheckout = null,}) {
  return _then(_CartSummary(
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
mixin _$Cart {

 List<CartLine> get items; CartSummary get summary;
/// Create a copy of Cart
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartCopyWith<Cart> get copyWith => _$CartCopyWithImpl<Cart>(this as Cart, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Cart&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.summary, summary) || other.summary == summary));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),summary);

@override
String toString() {
  return 'Cart(items: $items, summary: $summary)';
}


}

/// @nodoc
abstract mixin class $CartCopyWith<$Res>  {
  factory $CartCopyWith(Cart value, $Res Function(Cart) _then) = _$CartCopyWithImpl;
@useResult
$Res call({
 List<CartLine> items, CartSummary summary
});


$CartSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class _$CartCopyWithImpl<$Res>
    implements $CartCopyWith<$Res> {
  _$CartCopyWithImpl(this._self, this._then);

  final Cart _self;
  final $Res Function(Cart) _then;

/// Create a copy of Cart
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? summary = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CartLine>,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as CartSummary,
  ));
}
/// Create a copy of Cart
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CartSummaryCopyWith<$Res> get summary {
  
  return $CartSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [Cart].
extension CartPatterns on Cart {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Cart value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Cart() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Cart value)  $default,){
final _that = this;
switch (_that) {
case _Cart():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Cart value)?  $default,){
final _that = this;
switch (_that) {
case _Cart() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CartLine> items,  CartSummary summary)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Cart() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CartLine> items,  CartSummary summary)  $default,) {final _that = this;
switch (_that) {
case _Cart():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CartLine> items,  CartSummary summary)?  $default,) {final _that = this;
switch (_that) {
case _Cart() when $default != null:
return $default(_that.items,_that.summary);case _:
  return null;

}
}

}

/// @nodoc


class _Cart extends Cart {
  const _Cart({final  List<CartLine> items = const <CartLine>[], this.summary = const CartSummary()}): _items = items,super._();
  

 final  List<CartLine> _items;
@override@JsonKey() List<CartLine> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey() final  CartSummary summary;

/// Create a copy of Cart
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CartCopyWith<_Cart> get copyWith => __$CartCopyWithImpl<_Cart>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Cart&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.summary, summary) || other.summary == summary));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),summary);

@override
String toString() {
  return 'Cart(items: $items, summary: $summary)';
}


}

/// @nodoc
abstract mixin class _$CartCopyWith<$Res> implements $CartCopyWith<$Res> {
  factory _$CartCopyWith(_Cart value, $Res Function(_Cart) _then) = __$CartCopyWithImpl;
@override @useResult
$Res call({
 List<CartLine> items, CartSummary summary
});


@override $CartSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class __$CartCopyWithImpl<$Res>
    implements _$CartCopyWith<$Res> {
  __$CartCopyWithImpl(this._self, this._then);

  final _Cart _self;
  final $Res Function(_Cart) _then;

/// Create a copy of Cart
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? summary = null,}) {
  return _then(_Cart(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CartLine>,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as CartSummary,
  ));
}

/// Create a copy of Cart
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CartSummaryCopyWith<$Res> get summary {
  
  return $CartSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

/// @nodoc
mixin _$GuestCartEntry {

 String get productId; int? get variantId; int get quantity; bool get selected;
/// Create a copy of GuestCartEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuestCartEntryCopyWith<GuestCartEntry> get copyWith => _$GuestCartEntryCopyWithImpl<GuestCartEntry>(this as GuestCartEntry, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuestCartEntry&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.variantId, variantId) || other.variantId == variantId)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.selected, selected) || other.selected == selected));
}


@override
int get hashCode => Object.hash(runtimeType,productId,variantId,quantity,selected);

@override
String toString() {
  return 'GuestCartEntry(productId: $productId, variantId: $variantId, quantity: $quantity, selected: $selected)';
}


}

/// @nodoc
abstract mixin class $GuestCartEntryCopyWith<$Res>  {
  factory $GuestCartEntryCopyWith(GuestCartEntry value, $Res Function(GuestCartEntry) _then) = _$GuestCartEntryCopyWithImpl;
@useResult
$Res call({
 String productId, int? variantId, int quantity, bool selected
});




}
/// @nodoc
class _$GuestCartEntryCopyWithImpl<$Res>
    implements $GuestCartEntryCopyWith<$Res> {
  _$GuestCartEntryCopyWithImpl(this._self, this._then);

  final GuestCartEntry _self;
  final $Res Function(GuestCartEntry) _then;

/// Create a copy of GuestCartEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? variantId = freezed,Object? quantity = null,Object? selected = null,}) {
  return _then(_self.copyWith(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,variantId: freezed == variantId ? _self.variantId : variantId // ignore: cast_nullable_to_non_nullable
as int?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [GuestCartEntry].
extension GuestCartEntryPatterns on GuestCartEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GuestCartEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GuestCartEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GuestCartEntry value)  $default,){
final _that = this;
switch (_that) {
case _GuestCartEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GuestCartEntry value)?  $default,){
final _that = this;
switch (_that) {
case _GuestCartEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String productId,  int? variantId,  int quantity,  bool selected)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GuestCartEntry() when $default != null:
return $default(_that.productId,_that.variantId,_that.quantity,_that.selected);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String productId,  int? variantId,  int quantity,  bool selected)  $default,) {final _that = this;
switch (_that) {
case _GuestCartEntry():
return $default(_that.productId,_that.variantId,_that.quantity,_that.selected);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String productId,  int? variantId,  int quantity,  bool selected)?  $default,) {final _that = this;
switch (_that) {
case _GuestCartEntry() when $default != null:
return $default(_that.productId,_that.variantId,_that.quantity,_that.selected);case _:
  return null;

}
}

}

/// @nodoc


class _GuestCartEntry extends GuestCartEntry {
  const _GuestCartEntry({required this.productId, this.variantId, required this.quantity, this.selected = true}): super._();
  

@override final  String productId;
@override final  int? variantId;
@override final  int quantity;
@override@JsonKey() final  bool selected;

/// Create a copy of GuestCartEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GuestCartEntryCopyWith<_GuestCartEntry> get copyWith => __$GuestCartEntryCopyWithImpl<_GuestCartEntry>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GuestCartEntry&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.variantId, variantId) || other.variantId == variantId)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.selected, selected) || other.selected == selected));
}


@override
int get hashCode => Object.hash(runtimeType,productId,variantId,quantity,selected);

@override
String toString() {
  return 'GuestCartEntry(productId: $productId, variantId: $variantId, quantity: $quantity, selected: $selected)';
}


}

/// @nodoc
abstract mixin class _$GuestCartEntryCopyWith<$Res> implements $GuestCartEntryCopyWith<$Res> {
  factory _$GuestCartEntryCopyWith(_GuestCartEntry value, $Res Function(_GuestCartEntry) _then) = __$GuestCartEntryCopyWithImpl;
@override @useResult
$Res call({
 String productId, int? variantId, int quantity, bool selected
});




}
/// @nodoc
class __$GuestCartEntryCopyWithImpl<$Res>
    implements _$GuestCartEntryCopyWith<$Res> {
  __$GuestCartEntryCopyWithImpl(this._self, this._then);

  final _GuestCartEntry _self;
  final $Res Function(_GuestCartEntry) _then;

/// Create a copy of GuestCartEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? variantId = freezed,Object? quantity = null,Object? selected = null,}) {
  return _then(_GuestCartEntry(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,variantId: freezed == variantId ? _self.variantId : variantId // ignore: cast_nullable_to_non_nullable
as int?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
