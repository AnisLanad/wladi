// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OrderSummaryModel {

 String get id; String get number; String get status;@JsonKey(fromJson: _money) double get total; String get currency; int get itemCount; DateTime get createdAt; String? get thumbnail; List<String> get itemNames; String get trackingNumber;
/// Create a copy of OrderSummaryModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderSummaryModelCopyWith<OrderSummaryModel> get copyWith => _$OrderSummaryModelCopyWithImpl<OrderSummaryModel>(this as OrderSummaryModel, _$identity);

  /// Serializes this OrderSummaryModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderSummaryModel&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.status, status) || other.status == status)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.itemCount, itemCount) || other.itemCount == itemCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&const DeepCollectionEquality().equals(other.itemNames, itemNames)&&(identical(other.trackingNumber, trackingNumber) || other.trackingNumber == trackingNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,number,status,total,currency,itemCount,createdAt,thumbnail,const DeepCollectionEquality().hash(itemNames),trackingNumber);

@override
String toString() {
  return 'OrderSummaryModel(id: $id, number: $number, status: $status, total: $total, currency: $currency, itemCount: $itemCount, createdAt: $createdAt, thumbnail: $thumbnail, itemNames: $itemNames, trackingNumber: $trackingNumber)';
}


}

/// @nodoc
abstract mixin class $OrderSummaryModelCopyWith<$Res>  {
  factory $OrderSummaryModelCopyWith(OrderSummaryModel value, $Res Function(OrderSummaryModel) _then) = _$OrderSummaryModelCopyWithImpl;
@useResult
$Res call({
 String id, String number, String status,@JsonKey(fromJson: _money) double total, String currency, int itemCount, DateTime createdAt, String? thumbnail, List<String> itemNames, String trackingNumber
});




}
/// @nodoc
class _$OrderSummaryModelCopyWithImpl<$Res>
    implements $OrderSummaryModelCopyWith<$Res> {
  _$OrderSummaryModelCopyWithImpl(this._self, this._then);

  final OrderSummaryModel _self;
  final $Res Function(OrderSummaryModel) _then;

/// Create a copy of OrderSummaryModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? status = null,Object? total = null,Object? currency = null,Object? itemCount = null,Object? createdAt = null,Object? thumbnail = freezed,Object? itemNames = null,Object? trackingNumber = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,itemCount: null == itemCount ? _self.itemCount : itemCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,itemNames: null == itemNames ? _self.itemNames : itemNames // ignore: cast_nullable_to_non_nullable
as List<String>,trackingNumber: null == trackingNumber ? _self.trackingNumber : trackingNumber // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderSummaryModel].
extension OrderSummaryModelPatterns on OrderSummaryModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderSummaryModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderSummaryModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderSummaryModel value)  $default,){
final _that = this;
switch (_that) {
case _OrderSummaryModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderSummaryModel value)?  $default,){
final _that = this;
switch (_that) {
case _OrderSummaryModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String number,  String status, @JsonKey(fromJson: _money)  double total,  String currency,  int itemCount,  DateTime createdAt,  String? thumbnail,  List<String> itemNames,  String trackingNumber)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderSummaryModel() when $default != null:
return $default(_that.id,_that.number,_that.status,_that.total,_that.currency,_that.itemCount,_that.createdAt,_that.thumbnail,_that.itemNames,_that.trackingNumber);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String number,  String status, @JsonKey(fromJson: _money)  double total,  String currency,  int itemCount,  DateTime createdAt,  String? thumbnail,  List<String> itemNames,  String trackingNumber)  $default,) {final _that = this;
switch (_that) {
case _OrderSummaryModel():
return $default(_that.id,_that.number,_that.status,_that.total,_that.currency,_that.itemCount,_that.createdAt,_that.thumbnail,_that.itemNames,_that.trackingNumber);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String number,  String status, @JsonKey(fromJson: _money)  double total,  String currency,  int itemCount,  DateTime createdAt,  String? thumbnail,  List<String> itemNames,  String trackingNumber)?  $default,) {final _that = this;
switch (_that) {
case _OrderSummaryModel() when $default != null:
return $default(_that.id,_that.number,_that.status,_that.total,_that.currency,_that.itemCount,_that.createdAt,_that.thumbnail,_that.itemNames,_that.trackingNumber);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _OrderSummaryModel extends OrderSummaryModel {
  const _OrderSummaryModel({required this.id, required this.number, required this.status, @JsonKey(fromJson: _money) required this.total, this.currency = 'DZD', this.itemCount = 0, required this.createdAt, this.thumbnail, final  List<String> itemNames = const [], this.trackingNumber = ''}): _itemNames = itemNames,super._();
  factory _OrderSummaryModel.fromJson(Map<String, dynamic> json) => _$OrderSummaryModelFromJson(json);

@override final  String id;
@override final  String number;
@override final  String status;
@override@JsonKey(fromJson: _money) final  double total;
@override@JsonKey() final  String currency;
@override@JsonKey() final  int itemCount;
@override final  DateTime createdAt;
@override final  String? thumbnail;
 final  List<String> _itemNames;
@override@JsonKey() List<String> get itemNames {
  if (_itemNames is EqualUnmodifiableListView) return _itemNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_itemNames);
}

@override@JsonKey() final  String trackingNumber;

/// Create a copy of OrderSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderSummaryModelCopyWith<_OrderSummaryModel> get copyWith => __$OrderSummaryModelCopyWithImpl<_OrderSummaryModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderSummaryModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderSummaryModel&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.status, status) || other.status == status)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.itemCount, itemCount) || other.itemCount == itemCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&const DeepCollectionEquality().equals(other._itemNames, _itemNames)&&(identical(other.trackingNumber, trackingNumber) || other.trackingNumber == trackingNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,number,status,total,currency,itemCount,createdAt,thumbnail,const DeepCollectionEquality().hash(_itemNames),trackingNumber);

@override
String toString() {
  return 'OrderSummaryModel(id: $id, number: $number, status: $status, total: $total, currency: $currency, itemCount: $itemCount, createdAt: $createdAt, thumbnail: $thumbnail, itemNames: $itemNames, trackingNumber: $trackingNumber)';
}


}

/// @nodoc
abstract mixin class _$OrderSummaryModelCopyWith<$Res> implements $OrderSummaryModelCopyWith<$Res> {
  factory _$OrderSummaryModelCopyWith(_OrderSummaryModel value, $Res Function(_OrderSummaryModel) _then) = __$OrderSummaryModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String number, String status,@JsonKey(fromJson: _money) double total, String currency, int itemCount, DateTime createdAt, String? thumbnail, List<String> itemNames, String trackingNumber
});




}
/// @nodoc
class __$OrderSummaryModelCopyWithImpl<$Res>
    implements _$OrderSummaryModelCopyWith<$Res> {
  __$OrderSummaryModelCopyWithImpl(this._self, this._then);

  final _OrderSummaryModel _self;
  final $Res Function(_OrderSummaryModel) _then;

/// Create a copy of OrderSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? status = null,Object? total = null,Object? currency = null,Object? itemCount = null,Object? createdAt = null,Object? thumbnail = freezed,Object? itemNames = null,Object? trackingNumber = null,}) {
  return _then(_OrderSummaryModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,itemCount: null == itemCount ? _self.itemCount : itemCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,itemNames: null == itemNames ? _self._itemNames : itemNames // ignore: cast_nullable_to_non_nullable
as List<String>,trackingNumber: null == trackingNumber ? _self.trackingNumber : trackingNumber // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TimelineStepModel {

 String get status; String get label; DateTime? get at; bool get done;
/// Create a copy of TimelineStepModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineStepModelCopyWith<TimelineStepModel> get copyWith => _$TimelineStepModelCopyWithImpl<TimelineStepModel>(this as TimelineStepModel, _$identity);

  /// Serializes this TimelineStepModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineStepModel&&(identical(other.status, status) || other.status == status)&&(identical(other.label, label) || other.label == label)&&(identical(other.at, at) || other.at == at)&&(identical(other.done, done) || other.done == done));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,label,at,done);

@override
String toString() {
  return 'TimelineStepModel(status: $status, label: $label, at: $at, done: $done)';
}


}

/// @nodoc
abstract mixin class $TimelineStepModelCopyWith<$Res>  {
  factory $TimelineStepModelCopyWith(TimelineStepModel value, $Res Function(TimelineStepModel) _then) = _$TimelineStepModelCopyWithImpl;
@useResult
$Res call({
 String status, String label, DateTime? at, bool done
});




}
/// @nodoc
class _$TimelineStepModelCopyWithImpl<$Res>
    implements $TimelineStepModelCopyWith<$Res> {
  _$TimelineStepModelCopyWithImpl(this._self, this._then);

  final TimelineStepModel _self;
  final $Res Function(TimelineStepModel) _then;

/// Create a copy of TimelineStepModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? label = null,Object? at = freezed,Object? done = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TimelineStepModel].
extension TimelineStepModelPatterns on TimelineStepModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TimelineStepModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TimelineStepModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TimelineStepModel value)  $default,){
final _that = this;
switch (_that) {
case _TimelineStepModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TimelineStepModel value)?  $default,){
final _that = this;
switch (_that) {
case _TimelineStepModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  String label,  DateTime? at,  bool done)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TimelineStepModel() when $default != null:
return $default(_that.status,_that.label,_that.at,_that.done);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  String label,  DateTime? at,  bool done)  $default,) {final _that = this;
switch (_that) {
case _TimelineStepModel():
return $default(_that.status,_that.label,_that.at,_that.done);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  String label,  DateTime? at,  bool done)?  $default,) {final _that = this;
switch (_that) {
case _TimelineStepModel() when $default != null:
return $default(_that.status,_that.label,_that.at,_that.done);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _TimelineStepModel extends TimelineStepModel {
  const _TimelineStepModel({required this.status, this.label = '', this.at, this.done = false}): super._();
  factory _TimelineStepModel.fromJson(Map<String, dynamic> json) => _$TimelineStepModelFromJson(json);

@override final  String status;
@override@JsonKey() final  String label;
@override final  DateTime? at;
@override@JsonKey() final  bool done;

/// Create a copy of TimelineStepModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TimelineStepModelCopyWith<_TimelineStepModel> get copyWith => __$TimelineStepModelCopyWithImpl<_TimelineStepModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TimelineStepModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TimelineStepModel&&(identical(other.status, status) || other.status == status)&&(identical(other.label, label) || other.label == label)&&(identical(other.at, at) || other.at == at)&&(identical(other.done, done) || other.done == done));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,label,at,done);

@override
String toString() {
  return 'TimelineStepModel(status: $status, label: $label, at: $at, done: $done)';
}


}

/// @nodoc
abstract mixin class _$TimelineStepModelCopyWith<$Res> implements $TimelineStepModelCopyWith<$Res> {
  factory _$TimelineStepModelCopyWith(_TimelineStepModel value, $Res Function(_TimelineStepModel) _then) = __$TimelineStepModelCopyWithImpl;
@override @useResult
$Res call({
 String status, String label, DateTime? at, bool done
});




}
/// @nodoc
class __$TimelineStepModelCopyWithImpl<$Res>
    implements _$TimelineStepModelCopyWith<$Res> {
  __$TimelineStepModelCopyWithImpl(this._self, this._then);

  final _TimelineStepModel _self;
  final $Res Function(_TimelineStepModel) _then;

/// Create a copy of TimelineStepModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? label = null,Object? at = freezed,Object? done = null,}) {
  return _then(_TimelineStepModel(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$OrderLineModel {

 String? get productId; String get productSlug; String get name; String get category; String? get image; String? get size; String? get color; int get quantity;@JsonKey(fromJson: _money) double get unitPrice;@JsonKey(fromJson: _money) double get lineTotal; String? get reviewStatus; bool get canReview;
/// Create a copy of OrderLineModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderLineModelCopyWith<OrderLineModel> get copyWith => _$OrderLineModelCopyWithImpl<OrderLineModel>(this as OrderLineModel, _$identity);

  /// Serializes this OrderLineModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderLineModel&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.productSlug, productSlug) || other.productSlug == productSlug)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.image, image) || other.image == image)&&(identical(other.size, size) || other.size == size)&&(identical(other.color, color) || other.color == color)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal)&&(identical(other.reviewStatus, reviewStatus) || other.reviewStatus == reviewStatus)&&(identical(other.canReview, canReview) || other.canReview == canReview));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,productId,productSlug,name,category,image,size,color,quantity,unitPrice,lineTotal,reviewStatus,canReview);

@override
String toString() {
  return 'OrderLineModel(productId: $productId, productSlug: $productSlug, name: $name, category: $category, image: $image, size: $size, color: $color, quantity: $quantity, unitPrice: $unitPrice, lineTotal: $lineTotal, reviewStatus: $reviewStatus, canReview: $canReview)';
}


}

/// @nodoc
abstract mixin class $OrderLineModelCopyWith<$Res>  {
  factory $OrderLineModelCopyWith(OrderLineModel value, $Res Function(OrderLineModel) _then) = _$OrderLineModelCopyWithImpl;
@useResult
$Res call({
 String? productId, String productSlug, String name, String category, String? image, String? size, String? color, int quantity,@JsonKey(fromJson: _money) double unitPrice,@JsonKey(fromJson: _money) double lineTotal, String? reviewStatus, bool canReview
});




}
/// @nodoc
class _$OrderLineModelCopyWithImpl<$Res>
    implements $OrderLineModelCopyWith<$Res> {
  _$OrderLineModelCopyWithImpl(this._self, this._then);

  final OrderLineModel _self;
  final $Res Function(OrderLineModel) _then;

/// Create a copy of OrderLineModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = freezed,Object? productSlug = null,Object? name = null,Object? category = null,Object? image = freezed,Object? size = freezed,Object? color = freezed,Object? quantity = null,Object? unitPrice = null,Object? lineTotal = null,Object? reviewStatus = freezed,Object? canReview = null,}) {
  return _then(_self.copyWith(
productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,productSlug: null == productSlug ? _self.productSlug : productSlug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as double,reviewStatus: freezed == reviewStatus ? _self.reviewStatus : reviewStatus // ignore: cast_nullable_to_non_nullable
as String?,canReview: null == canReview ? _self.canReview : canReview // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderLineModel].
extension OrderLineModelPatterns on OrderLineModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderLineModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderLineModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderLineModel value)  $default,){
final _that = this;
switch (_that) {
case _OrderLineModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderLineModel value)?  $default,){
final _that = this;
switch (_that) {
case _OrderLineModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? productId,  String productSlug,  String name,  String category,  String? image,  String? size,  String? color,  int quantity, @JsonKey(fromJson: _money)  double unitPrice, @JsonKey(fromJson: _money)  double lineTotal,  String? reviewStatus,  bool canReview)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderLineModel() when $default != null:
return $default(_that.productId,_that.productSlug,_that.name,_that.category,_that.image,_that.size,_that.color,_that.quantity,_that.unitPrice,_that.lineTotal,_that.reviewStatus,_that.canReview);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? productId,  String productSlug,  String name,  String category,  String? image,  String? size,  String? color,  int quantity, @JsonKey(fromJson: _money)  double unitPrice, @JsonKey(fromJson: _money)  double lineTotal,  String? reviewStatus,  bool canReview)  $default,) {final _that = this;
switch (_that) {
case _OrderLineModel():
return $default(_that.productId,_that.productSlug,_that.name,_that.category,_that.image,_that.size,_that.color,_that.quantity,_that.unitPrice,_that.lineTotal,_that.reviewStatus,_that.canReview);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? productId,  String productSlug,  String name,  String category,  String? image,  String? size,  String? color,  int quantity, @JsonKey(fromJson: _money)  double unitPrice, @JsonKey(fromJson: _money)  double lineTotal,  String? reviewStatus,  bool canReview)?  $default,) {final _that = this;
switch (_that) {
case _OrderLineModel() when $default != null:
return $default(_that.productId,_that.productSlug,_that.name,_that.category,_that.image,_that.size,_that.color,_that.quantity,_that.unitPrice,_that.lineTotal,_that.reviewStatus,_that.canReview);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _OrderLineModel extends OrderLineModel {
  const _OrderLineModel({this.productId, this.productSlug = '', required this.name, this.category = '', this.image, this.size, this.color, required this.quantity, @JsonKey(fromJson: _money) required this.unitPrice, @JsonKey(fromJson: _money) required this.lineTotal, this.reviewStatus, this.canReview = false}): super._();
  factory _OrderLineModel.fromJson(Map<String, dynamic> json) => _$OrderLineModelFromJson(json);

@override final  String? productId;
@override@JsonKey() final  String productSlug;
@override final  String name;
@override@JsonKey() final  String category;
@override final  String? image;
@override final  String? size;
@override final  String? color;
@override final  int quantity;
@override@JsonKey(fromJson: _money) final  double unitPrice;
@override@JsonKey(fromJson: _money) final  double lineTotal;
@override final  String? reviewStatus;
@override@JsonKey() final  bool canReview;

/// Create a copy of OrderLineModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderLineModelCopyWith<_OrderLineModel> get copyWith => __$OrderLineModelCopyWithImpl<_OrderLineModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderLineModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderLineModel&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.productSlug, productSlug) || other.productSlug == productSlug)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.image, image) || other.image == image)&&(identical(other.size, size) || other.size == size)&&(identical(other.color, color) || other.color == color)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal)&&(identical(other.reviewStatus, reviewStatus) || other.reviewStatus == reviewStatus)&&(identical(other.canReview, canReview) || other.canReview == canReview));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,productId,productSlug,name,category,image,size,color,quantity,unitPrice,lineTotal,reviewStatus,canReview);

@override
String toString() {
  return 'OrderLineModel(productId: $productId, productSlug: $productSlug, name: $name, category: $category, image: $image, size: $size, color: $color, quantity: $quantity, unitPrice: $unitPrice, lineTotal: $lineTotal, reviewStatus: $reviewStatus, canReview: $canReview)';
}


}

/// @nodoc
abstract mixin class _$OrderLineModelCopyWith<$Res> implements $OrderLineModelCopyWith<$Res> {
  factory _$OrderLineModelCopyWith(_OrderLineModel value, $Res Function(_OrderLineModel) _then) = __$OrderLineModelCopyWithImpl;
@override @useResult
$Res call({
 String? productId, String productSlug, String name, String category, String? image, String? size, String? color, int quantity,@JsonKey(fromJson: _money) double unitPrice,@JsonKey(fromJson: _money) double lineTotal, String? reviewStatus, bool canReview
});




}
/// @nodoc
class __$OrderLineModelCopyWithImpl<$Res>
    implements _$OrderLineModelCopyWith<$Res> {
  __$OrderLineModelCopyWithImpl(this._self, this._then);

  final _OrderLineModel _self;
  final $Res Function(_OrderLineModel) _then;

/// Create a copy of OrderLineModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = freezed,Object? productSlug = null,Object? name = null,Object? category = null,Object? image = freezed,Object? size = freezed,Object? color = freezed,Object? quantity = null,Object? unitPrice = null,Object? lineTotal = null,Object? reviewStatus = freezed,Object? canReview = null,}) {
  return _then(_OrderLineModel(
productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,productSlug: null == productSlug ? _self.productSlug : productSlug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as double,reviewStatus: freezed == reviewStatus ? _self.reviewStatus : reviewStatus // ignore: cast_nullable_to_non_nullable
as String?,canReview: null == canReview ? _self.canReview : canReview // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$OrderDetailModel {

 String get id; String get number; String get status; String get statusLabel; DateTime get createdAt; String get paymentMethodLabel; String get paymentStatus;@JsonKey(fromJson: _money) double get subtotal;@JsonKey(fromJson: _money) double get shippingFee;@JsonKey(fromJson: _money) double get discount; String get discountLabel; String get couponCode;@JsonKey(fromJson: _money) double get total; String get currency; List<OrderLineModel> get items; Map<String, dynamic>? get shipping; List<TimelineStepModel> get timeline; String get trackingNumber; String? get trackingUrl; String get carrierStatus; bool get awaitingCall; DateTime? get callbackAt; bool get canCancel; bool get canReorder; bool get canReview; bool get canSubmitReceipt; String get cancelReasonLabel;
/// Create a copy of OrderDetailModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderDetailModelCopyWith<OrderDetailModel> get copyWith => _$OrderDetailModelCopyWithImpl<OrderDetailModel>(this as OrderDetailModel, _$identity);

  /// Serializes this OrderDetailModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderDetailModel&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusLabel, statusLabel) || other.statusLabel == statusLabel)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.paymentMethodLabel, paymentMethodLabel) || other.paymentMethodLabel == paymentMethodLabel)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.shippingFee, shippingFee) || other.shippingFee == shippingFee)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.discountLabel, discountLabel) || other.discountLabel == discountLabel)&&(identical(other.couponCode, couponCode) || other.couponCode == couponCode)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&const DeepCollectionEquality().equals(other.items, items)&&const DeepCollectionEquality().equals(other.shipping, shipping)&&const DeepCollectionEquality().equals(other.timeline, timeline)&&(identical(other.trackingNumber, trackingNumber) || other.trackingNumber == trackingNumber)&&(identical(other.trackingUrl, trackingUrl) || other.trackingUrl == trackingUrl)&&(identical(other.carrierStatus, carrierStatus) || other.carrierStatus == carrierStatus)&&(identical(other.awaitingCall, awaitingCall) || other.awaitingCall == awaitingCall)&&(identical(other.callbackAt, callbackAt) || other.callbackAt == callbackAt)&&(identical(other.canCancel, canCancel) || other.canCancel == canCancel)&&(identical(other.canReorder, canReorder) || other.canReorder == canReorder)&&(identical(other.canReview, canReview) || other.canReview == canReview)&&(identical(other.canSubmitReceipt, canSubmitReceipt) || other.canSubmitReceipt == canSubmitReceipt)&&(identical(other.cancelReasonLabel, cancelReasonLabel) || other.cancelReasonLabel == cancelReasonLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,number,status,statusLabel,createdAt,paymentMethodLabel,paymentStatus,subtotal,shippingFee,discount,discountLabel,couponCode,total,currency,const DeepCollectionEquality().hash(items),const DeepCollectionEquality().hash(shipping),const DeepCollectionEquality().hash(timeline),trackingNumber,trackingUrl,carrierStatus,awaitingCall,callbackAt,canCancel,canReorder,canReview,canSubmitReceipt,cancelReasonLabel]);

@override
String toString() {
  return 'OrderDetailModel(id: $id, number: $number, status: $status, statusLabel: $statusLabel, createdAt: $createdAt, paymentMethodLabel: $paymentMethodLabel, paymentStatus: $paymentStatus, subtotal: $subtotal, shippingFee: $shippingFee, discount: $discount, discountLabel: $discountLabel, couponCode: $couponCode, total: $total, currency: $currency, items: $items, shipping: $shipping, timeline: $timeline, trackingNumber: $trackingNumber, trackingUrl: $trackingUrl, carrierStatus: $carrierStatus, awaitingCall: $awaitingCall, callbackAt: $callbackAt, canCancel: $canCancel, canReorder: $canReorder, canReview: $canReview, canSubmitReceipt: $canSubmitReceipt, cancelReasonLabel: $cancelReasonLabel)';
}


}

/// @nodoc
abstract mixin class $OrderDetailModelCopyWith<$Res>  {
  factory $OrderDetailModelCopyWith(OrderDetailModel value, $Res Function(OrderDetailModel) _then) = _$OrderDetailModelCopyWithImpl;
@useResult
$Res call({
 String id, String number, String status, String statusLabel, DateTime createdAt, String paymentMethodLabel, String paymentStatus,@JsonKey(fromJson: _money) double subtotal,@JsonKey(fromJson: _money) double shippingFee,@JsonKey(fromJson: _money) double discount, String discountLabel, String couponCode,@JsonKey(fromJson: _money) double total, String currency, List<OrderLineModel> items, Map<String, dynamic>? shipping, List<TimelineStepModel> timeline, String trackingNumber, String? trackingUrl, String carrierStatus, bool awaitingCall, DateTime? callbackAt, bool canCancel, bool canReorder, bool canReview, bool canSubmitReceipt, String cancelReasonLabel
});




}
/// @nodoc
class _$OrderDetailModelCopyWithImpl<$Res>
    implements $OrderDetailModelCopyWith<$Res> {
  _$OrderDetailModelCopyWithImpl(this._self, this._then);

  final OrderDetailModel _self;
  final $Res Function(OrderDetailModel) _then;

/// Create a copy of OrderDetailModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? status = null,Object? statusLabel = null,Object? createdAt = null,Object? paymentMethodLabel = null,Object? paymentStatus = null,Object? subtotal = null,Object? shippingFee = null,Object? discount = null,Object? discountLabel = null,Object? couponCode = null,Object? total = null,Object? currency = null,Object? items = null,Object? shipping = freezed,Object? timeline = null,Object? trackingNumber = null,Object? trackingUrl = freezed,Object? carrierStatus = null,Object? awaitingCall = null,Object? callbackAt = freezed,Object? canCancel = null,Object? canReorder = null,Object? canReview = null,Object? canSubmitReceipt = null,Object? cancelReasonLabel = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,statusLabel: null == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,paymentMethodLabel: null == paymentMethodLabel ? _self.paymentMethodLabel : paymentMethodLabel // ignore: cast_nullable_to_non_nullable
as String,paymentStatus: null == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as String,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as double,shippingFee: null == shippingFee ? _self.shippingFee : shippingFee // ignore: cast_nullable_to_non_nullable
as double,discount: null == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as double,discountLabel: null == discountLabel ? _self.discountLabel : discountLabel // ignore: cast_nullable_to_non_nullable
as String,couponCode: null == couponCode ? _self.couponCode : couponCode // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<OrderLineModel>,shipping: freezed == shipping ? _self.shipping : shipping // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,timeline: null == timeline ? _self.timeline : timeline // ignore: cast_nullable_to_non_nullable
as List<TimelineStepModel>,trackingNumber: null == trackingNumber ? _self.trackingNumber : trackingNumber // ignore: cast_nullable_to_non_nullable
as String,trackingUrl: freezed == trackingUrl ? _self.trackingUrl : trackingUrl // ignore: cast_nullable_to_non_nullable
as String?,carrierStatus: null == carrierStatus ? _self.carrierStatus : carrierStatus // ignore: cast_nullable_to_non_nullable
as String,awaitingCall: null == awaitingCall ? _self.awaitingCall : awaitingCall // ignore: cast_nullable_to_non_nullable
as bool,callbackAt: freezed == callbackAt ? _self.callbackAt : callbackAt // ignore: cast_nullable_to_non_nullable
as DateTime?,canCancel: null == canCancel ? _self.canCancel : canCancel // ignore: cast_nullable_to_non_nullable
as bool,canReorder: null == canReorder ? _self.canReorder : canReorder // ignore: cast_nullable_to_non_nullable
as bool,canReview: null == canReview ? _self.canReview : canReview // ignore: cast_nullable_to_non_nullable
as bool,canSubmitReceipt: null == canSubmitReceipt ? _self.canSubmitReceipt : canSubmitReceipt // ignore: cast_nullable_to_non_nullable
as bool,cancelReasonLabel: null == cancelReasonLabel ? _self.cancelReasonLabel : cancelReasonLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderDetailModel].
extension OrderDetailModelPatterns on OrderDetailModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderDetailModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderDetailModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderDetailModel value)  $default,){
final _that = this;
switch (_that) {
case _OrderDetailModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderDetailModel value)?  $default,){
final _that = this;
switch (_that) {
case _OrderDetailModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String number,  String status,  String statusLabel,  DateTime createdAt,  String paymentMethodLabel,  String paymentStatus, @JsonKey(fromJson: _money)  double subtotal, @JsonKey(fromJson: _money)  double shippingFee, @JsonKey(fromJson: _money)  double discount,  String discountLabel,  String couponCode, @JsonKey(fromJson: _money)  double total,  String currency,  List<OrderLineModel> items,  Map<String, dynamic>? shipping,  List<TimelineStepModel> timeline,  String trackingNumber,  String? trackingUrl,  String carrierStatus,  bool awaitingCall,  DateTime? callbackAt,  bool canCancel,  bool canReorder,  bool canReview,  bool canSubmitReceipt,  String cancelReasonLabel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderDetailModel() when $default != null:
return $default(_that.id,_that.number,_that.status,_that.statusLabel,_that.createdAt,_that.paymentMethodLabel,_that.paymentStatus,_that.subtotal,_that.shippingFee,_that.discount,_that.discountLabel,_that.couponCode,_that.total,_that.currency,_that.items,_that.shipping,_that.timeline,_that.trackingNumber,_that.trackingUrl,_that.carrierStatus,_that.awaitingCall,_that.callbackAt,_that.canCancel,_that.canReorder,_that.canReview,_that.canSubmitReceipt,_that.cancelReasonLabel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String number,  String status,  String statusLabel,  DateTime createdAt,  String paymentMethodLabel,  String paymentStatus, @JsonKey(fromJson: _money)  double subtotal, @JsonKey(fromJson: _money)  double shippingFee, @JsonKey(fromJson: _money)  double discount,  String discountLabel,  String couponCode, @JsonKey(fromJson: _money)  double total,  String currency,  List<OrderLineModel> items,  Map<String, dynamic>? shipping,  List<TimelineStepModel> timeline,  String trackingNumber,  String? trackingUrl,  String carrierStatus,  bool awaitingCall,  DateTime? callbackAt,  bool canCancel,  bool canReorder,  bool canReview,  bool canSubmitReceipt,  String cancelReasonLabel)  $default,) {final _that = this;
switch (_that) {
case _OrderDetailModel():
return $default(_that.id,_that.number,_that.status,_that.statusLabel,_that.createdAt,_that.paymentMethodLabel,_that.paymentStatus,_that.subtotal,_that.shippingFee,_that.discount,_that.discountLabel,_that.couponCode,_that.total,_that.currency,_that.items,_that.shipping,_that.timeline,_that.trackingNumber,_that.trackingUrl,_that.carrierStatus,_that.awaitingCall,_that.callbackAt,_that.canCancel,_that.canReorder,_that.canReview,_that.canSubmitReceipt,_that.cancelReasonLabel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String number,  String status,  String statusLabel,  DateTime createdAt,  String paymentMethodLabel,  String paymentStatus, @JsonKey(fromJson: _money)  double subtotal, @JsonKey(fromJson: _money)  double shippingFee, @JsonKey(fromJson: _money)  double discount,  String discountLabel,  String couponCode, @JsonKey(fromJson: _money)  double total,  String currency,  List<OrderLineModel> items,  Map<String, dynamic>? shipping,  List<TimelineStepModel> timeline,  String trackingNumber,  String? trackingUrl,  String carrierStatus,  bool awaitingCall,  DateTime? callbackAt,  bool canCancel,  bool canReorder,  bool canReview,  bool canSubmitReceipt,  String cancelReasonLabel)?  $default,) {final _that = this;
switch (_that) {
case _OrderDetailModel() when $default != null:
return $default(_that.id,_that.number,_that.status,_that.statusLabel,_that.createdAt,_that.paymentMethodLabel,_that.paymentStatus,_that.subtotal,_that.shippingFee,_that.discount,_that.discountLabel,_that.couponCode,_that.total,_that.currency,_that.items,_that.shipping,_that.timeline,_that.trackingNumber,_that.trackingUrl,_that.carrierStatus,_that.awaitingCall,_that.callbackAt,_that.canCancel,_that.canReorder,_that.canReview,_that.canSubmitReceipt,_that.cancelReasonLabel);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _OrderDetailModel extends OrderDetailModel {
  const _OrderDetailModel({required this.id, required this.number, required this.status, this.statusLabel = '', required this.createdAt, this.paymentMethodLabel = '', this.paymentStatus = '', @JsonKey(fromJson: _money) required this.subtotal, @JsonKey(fromJson: _money) required this.shippingFee, @JsonKey(fromJson: _money) this.discount = 0, this.discountLabel = '', this.couponCode = '', @JsonKey(fromJson: _money) required this.total, this.currency = 'DZD', final  List<OrderLineModel> items = const [], final  Map<String, dynamic>? shipping, final  List<TimelineStepModel> timeline = const [], this.trackingNumber = '', this.trackingUrl, this.carrierStatus = '', this.awaitingCall = false, this.callbackAt, this.canCancel = false, this.canReorder = false, this.canReview = false, this.canSubmitReceipt = false, this.cancelReasonLabel = ''}): _items = items,_shipping = shipping,_timeline = timeline,super._();
  factory _OrderDetailModel.fromJson(Map<String, dynamic> json) => _$OrderDetailModelFromJson(json);

@override final  String id;
@override final  String number;
@override final  String status;
@override@JsonKey() final  String statusLabel;
@override final  DateTime createdAt;
@override@JsonKey() final  String paymentMethodLabel;
@override@JsonKey() final  String paymentStatus;
@override@JsonKey(fromJson: _money) final  double subtotal;
@override@JsonKey(fromJson: _money) final  double shippingFee;
@override@JsonKey(fromJson: _money) final  double discount;
@override@JsonKey() final  String discountLabel;
@override@JsonKey() final  String couponCode;
@override@JsonKey(fromJson: _money) final  double total;
@override@JsonKey() final  String currency;
 final  List<OrderLineModel> _items;
@override@JsonKey() List<OrderLineModel> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  Map<String, dynamic>? _shipping;
@override Map<String, dynamic>? get shipping {
  final value = _shipping;
  if (value == null) return null;
  if (_shipping is EqualUnmodifiableMapView) return _shipping;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  List<TimelineStepModel> _timeline;
@override@JsonKey() List<TimelineStepModel> get timeline {
  if (_timeline is EqualUnmodifiableListView) return _timeline;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_timeline);
}

@override@JsonKey() final  String trackingNumber;
@override final  String? trackingUrl;
@override@JsonKey() final  String carrierStatus;
@override@JsonKey() final  bool awaitingCall;
@override final  DateTime? callbackAt;
@override@JsonKey() final  bool canCancel;
@override@JsonKey() final  bool canReorder;
@override@JsonKey() final  bool canReview;
@override@JsonKey() final  bool canSubmitReceipt;
@override@JsonKey() final  String cancelReasonLabel;

/// Create a copy of OrderDetailModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderDetailModelCopyWith<_OrderDetailModel> get copyWith => __$OrderDetailModelCopyWithImpl<_OrderDetailModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderDetailModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderDetailModel&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusLabel, statusLabel) || other.statusLabel == statusLabel)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.paymentMethodLabel, paymentMethodLabel) || other.paymentMethodLabel == paymentMethodLabel)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.shippingFee, shippingFee) || other.shippingFee == shippingFee)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.discountLabel, discountLabel) || other.discountLabel == discountLabel)&&(identical(other.couponCode, couponCode) || other.couponCode == couponCode)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&const DeepCollectionEquality().equals(other._items, _items)&&const DeepCollectionEquality().equals(other._shipping, _shipping)&&const DeepCollectionEquality().equals(other._timeline, _timeline)&&(identical(other.trackingNumber, trackingNumber) || other.trackingNumber == trackingNumber)&&(identical(other.trackingUrl, trackingUrl) || other.trackingUrl == trackingUrl)&&(identical(other.carrierStatus, carrierStatus) || other.carrierStatus == carrierStatus)&&(identical(other.awaitingCall, awaitingCall) || other.awaitingCall == awaitingCall)&&(identical(other.callbackAt, callbackAt) || other.callbackAt == callbackAt)&&(identical(other.canCancel, canCancel) || other.canCancel == canCancel)&&(identical(other.canReorder, canReorder) || other.canReorder == canReorder)&&(identical(other.canReview, canReview) || other.canReview == canReview)&&(identical(other.canSubmitReceipt, canSubmitReceipt) || other.canSubmitReceipt == canSubmitReceipt)&&(identical(other.cancelReasonLabel, cancelReasonLabel) || other.cancelReasonLabel == cancelReasonLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,number,status,statusLabel,createdAt,paymentMethodLabel,paymentStatus,subtotal,shippingFee,discount,discountLabel,couponCode,total,currency,const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_shipping),const DeepCollectionEquality().hash(_timeline),trackingNumber,trackingUrl,carrierStatus,awaitingCall,callbackAt,canCancel,canReorder,canReview,canSubmitReceipt,cancelReasonLabel]);

@override
String toString() {
  return 'OrderDetailModel(id: $id, number: $number, status: $status, statusLabel: $statusLabel, createdAt: $createdAt, paymentMethodLabel: $paymentMethodLabel, paymentStatus: $paymentStatus, subtotal: $subtotal, shippingFee: $shippingFee, discount: $discount, discountLabel: $discountLabel, couponCode: $couponCode, total: $total, currency: $currency, items: $items, shipping: $shipping, timeline: $timeline, trackingNumber: $trackingNumber, trackingUrl: $trackingUrl, carrierStatus: $carrierStatus, awaitingCall: $awaitingCall, callbackAt: $callbackAt, canCancel: $canCancel, canReorder: $canReorder, canReview: $canReview, canSubmitReceipt: $canSubmitReceipt, cancelReasonLabel: $cancelReasonLabel)';
}


}

/// @nodoc
abstract mixin class _$OrderDetailModelCopyWith<$Res> implements $OrderDetailModelCopyWith<$Res> {
  factory _$OrderDetailModelCopyWith(_OrderDetailModel value, $Res Function(_OrderDetailModel) _then) = __$OrderDetailModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String number, String status, String statusLabel, DateTime createdAt, String paymentMethodLabel, String paymentStatus,@JsonKey(fromJson: _money) double subtotal,@JsonKey(fromJson: _money) double shippingFee,@JsonKey(fromJson: _money) double discount, String discountLabel, String couponCode,@JsonKey(fromJson: _money) double total, String currency, List<OrderLineModel> items, Map<String, dynamic>? shipping, List<TimelineStepModel> timeline, String trackingNumber, String? trackingUrl, String carrierStatus, bool awaitingCall, DateTime? callbackAt, bool canCancel, bool canReorder, bool canReview, bool canSubmitReceipt, String cancelReasonLabel
});




}
/// @nodoc
class __$OrderDetailModelCopyWithImpl<$Res>
    implements _$OrderDetailModelCopyWith<$Res> {
  __$OrderDetailModelCopyWithImpl(this._self, this._then);

  final _OrderDetailModel _self;
  final $Res Function(_OrderDetailModel) _then;

/// Create a copy of OrderDetailModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? status = null,Object? statusLabel = null,Object? createdAt = null,Object? paymentMethodLabel = null,Object? paymentStatus = null,Object? subtotal = null,Object? shippingFee = null,Object? discount = null,Object? discountLabel = null,Object? couponCode = null,Object? total = null,Object? currency = null,Object? items = null,Object? shipping = freezed,Object? timeline = null,Object? trackingNumber = null,Object? trackingUrl = freezed,Object? carrierStatus = null,Object? awaitingCall = null,Object? callbackAt = freezed,Object? canCancel = null,Object? canReorder = null,Object? canReview = null,Object? canSubmitReceipt = null,Object? cancelReasonLabel = null,}) {
  return _then(_OrderDetailModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,statusLabel: null == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,paymentMethodLabel: null == paymentMethodLabel ? _self.paymentMethodLabel : paymentMethodLabel // ignore: cast_nullable_to_non_nullable
as String,paymentStatus: null == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as String,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as double,shippingFee: null == shippingFee ? _self.shippingFee : shippingFee // ignore: cast_nullable_to_non_nullable
as double,discount: null == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as double,discountLabel: null == discountLabel ? _self.discountLabel : discountLabel // ignore: cast_nullable_to_non_nullable
as String,couponCode: null == couponCode ? _self.couponCode : couponCode // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OrderLineModel>,shipping: freezed == shipping ? _self._shipping : shipping // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,timeline: null == timeline ? _self._timeline : timeline // ignore: cast_nullable_to_non_nullable
as List<TimelineStepModel>,trackingNumber: null == trackingNumber ? _self.trackingNumber : trackingNumber // ignore: cast_nullable_to_non_nullable
as String,trackingUrl: freezed == trackingUrl ? _self.trackingUrl : trackingUrl // ignore: cast_nullable_to_non_nullable
as String?,carrierStatus: null == carrierStatus ? _self.carrierStatus : carrierStatus // ignore: cast_nullable_to_non_nullable
as String,awaitingCall: null == awaitingCall ? _self.awaitingCall : awaitingCall // ignore: cast_nullable_to_non_nullable
as bool,callbackAt: freezed == callbackAt ? _self.callbackAt : callbackAt // ignore: cast_nullable_to_non_nullable
as DateTime?,canCancel: null == canCancel ? _self.canCancel : canCancel // ignore: cast_nullable_to_non_nullable
as bool,canReorder: null == canReorder ? _self.canReorder : canReorder // ignore: cast_nullable_to_non_nullable
as bool,canReview: null == canReview ? _self.canReview : canReview // ignore: cast_nullable_to_non_nullable
as bool,canSubmitReceipt: null == canSubmitReceipt ? _self.canSubmitReceipt : canSubmitReceipt // ignore: cast_nullable_to_non_nullable
as bool,cancelReasonLabel: null == cancelReasonLabel ? _self.cancelReasonLabel : cancelReasonLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
