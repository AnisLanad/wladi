// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_entities.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OrderSummary {

 String get id; String get number; OrderStatus get status; double get total; String get currency; int get itemCount; DateTime get createdAt; String? get thumbnail; List<String> get itemNames; String get trackingNumber;
/// Create a copy of OrderSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderSummaryCopyWith<OrderSummary> get copyWith => _$OrderSummaryCopyWithImpl<OrderSummary>(this as OrderSummary, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.status, status) || other.status == status)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.itemCount, itemCount) || other.itemCount == itemCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&const DeepCollectionEquality().equals(other.itemNames, itemNames)&&(identical(other.trackingNumber, trackingNumber) || other.trackingNumber == trackingNumber));
}


@override
int get hashCode => Object.hash(runtimeType,id,number,status,total,currency,itemCount,createdAt,thumbnail,const DeepCollectionEquality().hash(itemNames),trackingNumber);

@override
String toString() {
  return 'OrderSummary(id: $id, number: $number, status: $status, total: $total, currency: $currency, itemCount: $itemCount, createdAt: $createdAt, thumbnail: $thumbnail, itemNames: $itemNames, trackingNumber: $trackingNumber)';
}


}

/// @nodoc
abstract mixin class $OrderSummaryCopyWith<$Res>  {
  factory $OrderSummaryCopyWith(OrderSummary value, $Res Function(OrderSummary) _then) = _$OrderSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String number, OrderStatus status, double total, String currency, int itemCount, DateTime createdAt, String? thumbnail, List<String> itemNames, String trackingNumber
});




}
/// @nodoc
class _$OrderSummaryCopyWithImpl<$Res>
    implements $OrderSummaryCopyWith<$Res> {
  _$OrderSummaryCopyWithImpl(this._self, this._then);

  final OrderSummary _self;
  final $Res Function(OrderSummary) _then;

/// Create a copy of OrderSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? status = null,Object? total = null,Object? currency = null,Object? itemCount = null,Object? createdAt = null,Object? thumbnail = freezed,Object? itemNames = null,Object? trackingNumber = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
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


/// Adds pattern-matching-related methods to [OrderSummary].
extension OrderSummaryPatterns on OrderSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderSummary value)  $default,){
final _that = this;
switch (_that) {
case _OrderSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderSummary value)?  $default,){
final _that = this;
switch (_that) {
case _OrderSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String number,  OrderStatus status,  double total,  String currency,  int itemCount,  DateTime createdAt,  String? thumbnail,  List<String> itemNames,  String trackingNumber)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderSummary() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String number,  OrderStatus status,  double total,  String currency,  int itemCount,  DateTime createdAt,  String? thumbnail,  List<String> itemNames,  String trackingNumber)  $default,) {final _that = this;
switch (_that) {
case _OrderSummary():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String number,  OrderStatus status,  double total,  String currency,  int itemCount,  DateTime createdAt,  String? thumbnail,  List<String> itemNames,  String trackingNumber)?  $default,) {final _that = this;
switch (_that) {
case _OrderSummary() when $default != null:
return $default(_that.id,_that.number,_that.status,_that.total,_that.currency,_that.itemCount,_that.createdAt,_that.thumbnail,_that.itemNames,_that.trackingNumber);case _:
  return null;

}
}

}

/// @nodoc


class _OrderSummary implements OrderSummary {
  const _OrderSummary({required this.id, required this.number, required this.status, required this.total, this.currency = 'DZD', this.itemCount = 0, required this.createdAt, this.thumbnail, final  List<String> itemNames = const [], this.trackingNumber = ''}): _itemNames = itemNames;
  

@override final  String id;
@override final  String number;
@override final  OrderStatus status;
@override final  double total;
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

/// Create a copy of OrderSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderSummaryCopyWith<_OrderSummary> get copyWith => __$OrderSummaryCopyWithImpl<_OrderSummary>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.status, status) || other.status == status)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.itemCount, itemCount) || other.itemCount == itemCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&const DeepCollectionEquality().equals(other._itemNames, _itemNames)&&(identical(other.trackingNumber, trackingNumber) || other.trackingNumber == trackingNumber));
}


@override
int get hashCode => Object.hash(runtimeType,id,number,status,total,currency,itemCount,createdAt,thumbnail,const DeepCollectionEquality().hash(_itemNames),trackingNumber);

@override
String toString() {
  return 'OrderSummary(id: $id, number: $number, status: $status, total: $total, currency: $currency, itemCount: $itemCount, createdAt: $createdAt, thumbnail: $thumbnail, itemNames: $itemNames, trackingNumber: $trackingNumber)';
}


}

/// @nodoc
abstract mixin class _$OrderSummaryCopyWith<$Res> implements $OrderSummaryCopyWith<$Res> {
  factory _$OrderSummaryCopyWith(_OrderSummary value, $Res Function(_OrderSummary) _then) = __$OrderSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String number, OrderStatus status, double total, String currency, int itemCount, DateTime createdAt, String? thumbnail, List<String> itemNames, String trackingNumber
});




}
/// @nodoc
class __$OrderSummaryCopyWithImpl<$Res>
    implements _$OrderSummaryCopyWith<$Res> {
  __$OrderSummaryCopyWithImpl(this._self, this._then);

  final _OrderSummary _self;
  final $Res Function(_OrderSummary) _then;

/// Create a copy of OrderSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? status = null,Object? total = null,Object? currency = null,Object? itemCount = null,Object? createdAt = null,Object? thumbnail = freezed,Object? itemNames = null,Object? trackingNumber = null,}) {
  return _then(_OrderSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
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
mixin _$OrderPage {

 List<OrderSummary> get items; int get page; int get total; Map<OrdersTab, int> get counts;
/// Create a copy of OrderPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderPageCopyWith<OrderPage> get copyWith => _$OrderPageCopyWithImpl<OrderPage>(this as OrderPage, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderPage&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.page, page) || other.page == page)&&(identical(other.total, total) || other.total == total)&&const DeepCollectionEquality().equals(other.counts, counts));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),page,total,const DeepCollectionEquality().hash(counts));

@override
String toString() {
  return 'OrderPage(items: $items, page: $page, total: $total, counts: $counts)';
}


}

/// @nodoc
abstract mixin class $OrderPageCopyWith<$Res>  {
  factory $OrderPageCopyWith(OrderPage value, $Res Function(OrderPage) _then) = _$OrderPageCopyWithImpl;
@useResult
$Res call({
 List<OrderSummary> items, int page, int total, Map<OrdersTab, int> counts
});




}
/// @nodoc
class _$OrderPageCopyWithImpl<$Res>
    implements $OrderPageCopyWith<$Res> {
  _$OrderPageCopyWithImpl(this._self, this._then);

  final OrderPage _self;
  final $Res Function(OrderPage) _then;

/// Create a copy of OrderPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? page = null,Object? total = null,Object? counts = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<OrderSummary>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,counts: null == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as Map<OrdersTab, int>,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderPage].
extension OrderPagePatterns on OrderPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderPage value)  $default,){
final _that = this;
switch (_that) {
case _OrderPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderPage value)?  $default,){
final _that = this;
switch (_that) {
case _OrderPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<OrderSummary> items,  int page,  int total,  Map<OrdersTab, int> counts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderPage() when $default != null:
return $default(_that.items,_that.page,_that.total,_that.counts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<OrderSummary> items,  int page,  int total,  Map<OrdersTab, int> counts)  $default,) {final _that = this;
switch (_that) {
case _OrderPage():
return $default(_that.items,_that.page,_that.total,_that.counts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<OrderSummary> items,  int page,  int total,  Map<OrdersTab, int> counts)?  $default,) {final _that = this;
switch (_that) {
case _OrderPage() when $default != null:
return $default(_that.items,_that.page,_that.total,_that.counts);case _:
  return null;

}
}

}

/// @nodoc


class _OrderPage extends OrderPage {
  const _OrderPage({required final  List<OrderSummary> items, required this.page, required this.total, final  Map<OrdersTab, int> counts = const {}}): _items = items,_counts = counts,super._();
  

 final  List<OrderSummary> _items;
@override List<OrderSummary> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int page;
@override final  int total;
 final  Map<OrdersTab, int> _counts;
@override@JsonKey() Map<OrdersTab, int> get counts {
  if (_counts is EqualUnmodifiableMapView) return _counts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_counts);
}


/// Create a copy of OrderPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderPageCopyWith<_OrderPage> get copyWith => __$OrderPageCopyWithImpl<_OrderPage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderPage&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.page, page) || other.page == page)&&(identical(other.total, total) || other.total == total)&&const DeepCollectionEquality().equals(other._counts, _counts));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),page,total,const DeepCollectionEquality().hash(_counts));

@override
String toString() {
  return 'OrderPage(items: $items, page: $page, total: $total, counts: $counts)';
}


}

/// @nodoc
abstract mixin class _$OrderPageCopyWith<$Res> implements $OrderPageCopyWith<$Res> {
  factory _$OrderPageCopyWith(_OrderPage value, $Res Function(_OrderPage) _then) = __$OrderPageCopyWithImpl;
@override @useResult
$Res call({
 List<OrderSummary> items, int page, int total, Map<OrdersTab, int> counts
});




}
/// @nodoc
class __$OrderPageCopyWithImpl<$Res>
    implements _$OrderPageCopyWith<$Res> {
  __$OrderPageCopyWithImpl(this._self, this._then);

  final _OrderPage _self;
  final $Res Function(_OrderPage) _then;

/// Create a copy of OrderPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? page = null,Object? total = null,Object? counts = null,}) {
  return _then(_OrderPage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OrderSummary>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,counts: null == counts ? _self._counts : counts // ignore: cast_nullable_to_non_nullable
as Map<OrdersTab, int>,
  ));
}


}

/// @nodoc
mixin _$TimelineStep {

 OrderStatus get status; String get label; DateTime? get at; bool get done;
/// Create a copy of TimelineStep
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineStepCopyWith<TimelineStep> get copyWith => _$TimelineStepCopyWithImpl<TimelineStep>(this as TimelineStep, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineStep&&(identical(other.status, status) || other.status == status)&&(identical(other.label, label) || other.label == label)&&(identical(other.at, at) || other.at == at)&&(identical(other.done, done) || other.done == done));
}


@override
int get hashCode => Object.hash(runtimeType,status,label,at,done);

@override
String toString() {
  return 'TimelineStep(status: $status, label: $label, at: $at, done: $done)';
}


}

/// @nodoc
abstract mixin class $TimelineStepCopyWith<$Res>  {
  factory $TimelineStepCopyWith(TimelineStep value, $Res Function(TimelineStep) _then) = _$TimelineStepCopyWithImpl;
@useResult
$Res call({
 OrderStatus status, String label, DateTime? at, bool done
});




}
/// @nodoc
class _$TimelineStepCopyWithImpl<$Res>
    implements $TimelineStepCopyWith<$Res> {
  _$TimelineStepCopyWithImpl(this._self, this._then);

  final TimelineStep _self;
  final $Res Function(TimelineStep) _then;

/// Create a copy of TimelineStep
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? label = null,Object? at = freezed,Object? done = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TimelineStep].
extension TimelineStepPatterns on TimelineStep {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TimelineStep value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TimelineStep() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TimelineStep value)  $default,){
final _that = this;
switch (_that) {
case _TimelineStep():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TimelineStep value)?  $default,){
final _that = this;
switch (_that) {
case _TimelineStep() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( OrderStatus status,  String label,  DateTime? at,  bool done)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TimelineStep() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( OrderStatus status,  String label,  DateTime? at,  bool done)  $default,) {final _that = this;
switch (_that) {
case _TimelineStep():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( OrderStatus status,  String label,  DateTime? at,  bool done)?  $default,) {final _that = this;
switch (_that) {
case _TimelineStep() when $default != null:
return $default(_that.status,_that.label,_that.at,_that.done);case _:
  return null;

}
}

}

/// @nodoc


class _TimelineStep implements TimelineStep {
  const _TimelineStep({required this.status, required this.label, this.at, this.done = false});
  

@override final  OrderStatus status;
@override final  String label;
@override final  DateTime? at;
@override@JsonKey() final  bool done;

/// Create a copy of TimelineStep
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TimelineStepCopyWith<_TimelineStep> get copyWith => __$TimelineStepCopyWithImpl<_TimelineStep>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TimelineStep&&(identical(other.status, status) || other.status == status)&&(identical(other.label, label) || other.label == label)&&(identical(other.at, at) || other.at == at)&&(identical(other.done, done) || other.done == done));
}


@override
int get hashCode => Object.hash(runtimeType,status,label,at,done);

@override
String toString() {
  return 'TimelineStep(status: $status, label: $label, at: $at, done: $done)';
}


}

/// @nodoc
abstract mixin class _$TimelineStepCopyWith<$Res> implements $TimelineStepCopyWith<$Res> {
  factory _$TimelineStepCopyWith(_TimelineStep value, $Res Function(_TimelineStep) _then) = __$TimelineStepCopyWithImpl;
@override @useResult
$Res call({
 OrderStatus status, String label, DateTime? at, bool done
});




}
/// @nodoc
class __$TimelineStepCopyWithImpl<$Res>
    implements _$TimelineStepCopyWith<$Res> {
  __$TimelineStepCopyWithImpl(this._self, this._then);

  final _TimelineStep _self;
  final $Res Function(_TimelineStep) _then;

/// Create a copy of TimelineStep
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? label = null,Object? at = freezed,Object? done = null,}) {
  return _then(_TimelineStep(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$OrderLine {

/// Nul si le produit a été retiré du catalogue.
 String? get productId; String get productSlug; String get name; String get category; String? get image; String? get size; String? get color; int get quantity; double get unitPrice; double get lineTotal;/// Avis du client sur ce produit (commande livrée, Module 11) :
/// `null` (pas d'avis), `pending`, `approved` ou `rejected`.
 String? get reviewStatus; bool get canReview;
/// Create a copy of OrderLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderLineCopyWith<OrderLine> get copyWith => _$OrderLineCopyWithImpl<OrderLine>(this as OrderLine, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderLine&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.productSlug, productSlug) || other.productSlug == productSlug)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.image, image) || other.image == image)&&(identical(other.size, size) || other.size == size)&&(identical(other.color, color) || other.color == color)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal)&&(identical(other.reviewStatus, reviewStatus) || other.reviewStatus == reviewStatus)&&(identical(other.canReview, canReview) || other.canReview == canReview));
}


@override
int get hashCode => Object.hash(runtimeType,productId,productSlug,name,category,image,size,color,quantity,unitPrice,lineTotal,reviewStatus,canReview);

@override
String toString() {
  return 'OrderLine(productId: $productId, productSlug: $productSlug, name: $name, category: $category, image: $image, size: $size, color: $color, quantity: $quantity, unitPrice: $unitPrice, lineTotal: $lineTotal, reviewStatus: $reviewStatus, canReview: $canReview)';
}


}

/// @nodoc
abstract mixin class $OrderLineCopyWith<$Res>  {
  factory $OrderLineCopyWith(OrderLine value, $Res Function(OrderLine) _then) = _$OrderLineCopyWithImpl;
@useResult
$Res call({
 String? productId, String productSlug, String name, String category, String? image, String? size, String? color, int quantity, double unitPrice, double lineTotal, String? reviewStatus, bool canReview
});




}
/// @nodoc
class _$OrderLineCopyWithImpl<$Res>
    implements $OrderLineCopyWith<$Res> {
  _$OrderLineCopyWithImpl(this._self, this._then);

  final OrderLine _self;
  final $Res Function(OrderLine) _then;

/// Create a copy of OrderLine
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


/// Adds pattern-matching-related methods to [OrderLine].
extension OrderLinePatterns on OrderLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderLine value)  $default,){
final _that = this;
switch (_that) {
case _OrderLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderLine value)?  $default,){
final _that = this;
switch (_that) {
case _OrderLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? productId,  String productSlug,  String name,  String category,  String? image,  String? size,  String? color,  int quantity,  double unitPrice,  double lineTotal,  String? reviewStatus,  bool canReview)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderLine() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? productId,  String productSlug,  String name,  String category,  String? image,  String? size,  String? color,  int quantity,  double unitPrice,  double lineTotal,  String? reviewStatus,  bool canReview)  $default,) {final _that = this;
switch (_that) {
case _OrderLine():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? productId,  String productSlug,  String name,  String category,  String? image,  String? size,  String? color,  int quantity,  double unitPrice,  double lineTotal,  String? reviewStatus,  bool canReview)?  $default,) {final _that = this;
switch (_that) {
case _OrderLine() when $default != null:
return $default(_that.productId,_that.productSlug,_that.name,_that.category,_that.image,_that.size,_that.color,_that.quantity,_that.unitPrice,_that.lineTotal,_that.reviewStatus,_that.canReview);case _:
  return null;

}
}

}

/// @nodoc


class _OrderLine implements OrderLine {
  const _OrderLine({this.productId, this.productSlug = '', required this.name, this.category = '', this.image, this.size, this.color, required this.quantity, required this.unitPrice, required this.lineTotal, this.reviewStatus, this.canReview = false});
  

/// Nul si le produit a été retiré du catalogue.
@override final  String? productId;
@override@JsonKey() final  String productSlug;
@override final  String name;
@override@JsonKey() final  String category;
@override final  String? image;
@override final  String? size;
@override final  String? color;
@override final  int quantity;
@override final  double unitPrice;
@override final  double lineTotal;
/// Avis du client sur ce produit (commande livrée, Module 11) :
/// `null` (pas d'avis), `pending`, `approved` ou `rejected`.
@override final  String? reviewStatus;
@override@JsonKey() final  bool canReview;

/// Create a copy of OrderLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderLineCopyWith<_OrderLine> get copyWith => __$OrderLineCopyWithImpl<_OrderLine>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderLine&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.productSlug, productSlug) || other.productSlug == productSlug)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.image, image) || other.image == image)&&(identical(other.size, size) || other.size == size)&&(identical(other.color, color) || other.color == color)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal)&&(identical(other.reviewStatus, reviewStatus) || other.reviewStatus == reviewStatus)&&(identical(other.canReview, canReview) || other.canReview == canReview));
}


@override
int get hashCode => Object.hash(runtimeType,productId,productSlug,name,category,image,size,color,quantity,unitPrice,lineTotal,reviewStatus,canReview);

@override
String toString() {
  return 'OrderLine(productId: $productId, productSlug: $productSlug, name: $name, category: $category, image: $image, size: $size, color: $color, quantity: $quantity, unitPrice: $unitPrice, lineTotal: $lineTotal, reviewStatus: $reviewStatus, canReview: $canReview)';
}


}

/// @nodoc
abstract mixin class _$OrderLineCopyWith<$Res> implements $OrderLineCopyWith<$Res> {
  factory _$OrderLineCopyWith(_OrderLine value, $Res Function(_OrderLine) _then) = __$OrderLineCopyWithImpl;
@override @useResult
$Res call({
 String? productId, String productSlug, String name, String category, String? image, String? size, String? color, int quantity, double unitPrice, double lineTotal, String? reviewStatus, bool canReview
});




}
/// @nodoc
class __$OrderLineCopyWithImpl<$Res>
    implements _$OrderLineCopyWith<$Res> {
  __$OrderLineCopyWithImpl(this._self, this._then);

  final _OrderLine _self;
  final $Res Function(_OrderLine) _then;

/// Create a copy of OrderLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = freezed,Object? productSlug = null,Object? name = null,Object? category = null,Object? image = freezed,Object? size = freezed,Object? color = freezed,Object? quantity = null,Object? unitPrice = null,Object? lineTotal = null,Object? reviewStatus = freezed,Object? canReview = null,}) {
  return _then(_OrderLine(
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
mixin _$OrderShipping {

 String get fullName; String get phone; String get line; String get modeLabel; String? get stopdeskName;
/// Create a copy of OrderShipping
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderShippingCopyWith<OrderShipping> get copyWith => _$OrderShippingCopyWithImpl<OrderShipping>(this as OrderShipping, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderShipping&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.line, line) || other.line == line)&&(identical(other.modeLabel, modeLabel) || other.modeLabel == modeLabel)&&(identical(other.stopdeskName, stopdeskName) || other.stopdeskName == stopdeskName));
}


@override
int get hashCode => Object.hash(runtimeType,fullName,phone,line,modeLabel,stopdeskName);

@override
String toString() {
  return 'OrderShipping(fullName: $fullName, phone: $phone, line: $line, modeLabel: $modeLabel, stopdeskName: $stopdeskName)';
}


}

/// @nodoc
abstract mixin class $OrderShippingCopyWith<$Res>  {
  factory $OrderShippingCopyWith(OrderShipping value, $Res Function(OrderShipping) _then) = _$OrderShippingCopyWithImpl;
@useResult
$Res call({
 String fullName, String phone, String line, String modeLabel, String? stopdeskName
});




}
/// @nodoc
class _$OrderShippingCopyWithImpl<$Res>
    implements $OrderShippingCopyWith<$Res> {
  _$OrderShippingCopyWithImpl(this._self, this._then);

  final OrderShipping _self;
  final $Res Function(OrderShipping) _then;

/// Create a copy of OrderShipping
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fullName = null,Object? phone = null,Object? line = null,Object? modeLabel = null,Object? stopdeskName = freezed,}) {
  return _then(_self.copyWith(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,line: null == line ? _self.line : line // ignore: cast_nullable_to_non_nullable
as String,modeLabel: null == modeLabel ? _self.modeLabel : modeLabel // ignore: cast_nullable_to_non_nullable
as String,stopdeskName: freezed == stopdeskName ? _self.stopdeskName : stopdeskName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderShipping].
extension OrderShippingPatterns on OrderShipping {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderShipping value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderShipping() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderShipping value)  $default,){
final _that = this;
switch (_that) {
case _OrderShipping():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderShipping value)?  $default,){
final _that = this;
switch (_that) {
case _OrderShipping() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fullName,  String phone,  String line,  String modeLabel,  String? stopdeskName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderShipping() when $default != null:
return $default(_that.fullName,_that.phone,_that.line,_that.modeLabel,_that.stopdeskName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fullName,  String phone,  String line,  String modeLabel,  String? stopdeskName)  $default,) {final _that = this;
switch (_that) {
case _OrderShipping():
return $default(_that.fullName,_that.phone,_that.line,_that.modeLabel,_that.stopdeskName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fullName,  String phone,  String line,  String modeLabel,  String? stopdeskName)?  $default,) {final _that = this;
switch (_that) {
case _OrderShipping() when $default != null:
return $default(_that.fullName,_that.phone,_that.line,_that.modeLabel,_that.stopdeskName);case _:
  return null;

}
}

}

/// @nodoc


class _OrderShipping implements OrderShipping {
  const _OrderShipping({this.fullName = '', this.phone = '', this.line = '', this.modeLabel = '', this.stopdeskName});
  

@override@JsonKey() final  String fullName;
@override@JsonKey() final  String phone;
@override@JsonKey() final  String line;
@override@JsonKey() final  String modeLabel;
@override final  String? stopdeskName;

/// Create a copy of OrderShipping
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderShippingCopyWith<_OrderShipping> get copyWith => __$OrderShippingCopyWithImpl<_OrderShipping>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderShipping&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.line, line) || other.line == line)&&(identical(other.modeLabel, modeLabel) || other.modeLabel == modeLabel)&&(identical(other.stopdeskName, stopdeskName) || other.stopdeskName == stopdeskName));
}


@override
int get hashCode => Object.hash(runtimeType,fullName,phone,line,modeLabel,stopdeskName);

@override
String toString() {
  return 'OrderShipping(fullName: $fullName, phone: $phone, line: $line, modeLabel: $modeLabel, stopdeskName: $stopdeskName)';
}


}

/// @nodoc
abstract mixin class _$OrderShippingCopyWith<$Res> implements $OrderShippingCopyWith<$Res> {
  factory _$OrderShippingCopyWith(_OrderShipping value, $Res Function(_OrderShipping) _then) = __$OrderShippingCopyWithImpl;
@override @useResult
$Res call({
 String fullName, String phone, String line, String modeLabel, String? stopdeskName
});




}
/// @nodoc
class __$OrderShippingCopyWithImpl<$Res>
    implements _$OrderShippingCopyWith<$Res> {
  __$OrderShippingCopyWithImpl(this._self, this._then);

  final _OrderShipping _self;
  final $Res Function(_OrderShipping) _then;

/// Create a copy of OrderShipping
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fullName = null,Object? phone = null,Object? line = null,Object? modeLabel = null,Object? stopdeskName = freezed,}) {
  return _then(_OrderShipping(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,line: null == line ? _self.line : line // ignore: cast_nullable_to_non_nullable
as String,modeLabel: null == modeLabel ? _self.modeLabel : modeLabel // ignore: cast_nullable_to_non_nullable
as String,stopdeskName: freezed == stopdeskName ? _self.stopdeskName : stopdeskName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$OrderDetail {

 String get id; String get number; OrderStatus get status; String get statusLabel; DateTime get createdAt; String get paymentMethodLabel; String get paymentStatus; double get subtotal; double get shippingFee; double get discount; String get discountLabel; String get couponCode; double get total; String get currency; List<OrderLine> get items; OrderShipping get shipping; List<TimelineStep> get timeline; String get trackingNumber; String? get trackingUrl; String get carrierStatus; bool get awaitingCall; DateTime? get callbackAt; bool get canCancel; bool get canReorder; bool get canReview; bool get canSubmitReceipt; String get cancelReasonLabel;
/// Create a copy of OrderDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderDetailCopyWith<OrderDetail> get copyWith => _$OrderDetailCopyWithImpl<OrderDetail>(this as OrderDetail, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderDetail&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusLabel, statusLabel) || other.statusLabel == statusLabel)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.paymentMethodLabel, paymentMethodLabel) || other.paymentMethodLabel == paymentMethodLabel)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.shippingFee, shippingFee) || other.shippingFee == shippingFee)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.discountLabel, discountLabel) || other.discountLabel == discountLabel)&&(identical(other.couponCode, couponCode) || other.couponCode == couponCode)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.shipping, shipping) || other.shipping == shipping)&&const DeepCollectionEquality().equals(other.timeline, timeline)&&(identical(other.trackingNumber, trackingNumber) || other.trackingNumber == trackingNumber)&&(identical(other.trackingUrl, trackingUrl) || other.trackingUrl == trackingUrl)&&(identical(other.carrierStatus, carrierStatus) || other.carrierStatus == carrierStatus)&&(identical(other.awaitingCall, awaitingCall) || other.awaitingCall == awaitingCall)&&(identical(other.callbackAt, callbackAt) || other.callbackAt == callbackAt)&&(identical(other.canCancel, canCancel) || other.canCancel == canCancel)&&(identical(other.canReorder, canReorder) || other.canReorder == canReorder)&&(identical(other.canReview, canReview) || other.canReview == canReview)&&(identical(other.canSubmitReceipt, canSubmitReceipt) || other.canSubmitReceipt == canSubmitReceipt)&&(identical(other.cancelReasonLabel, cancelReasonLabel) || other.cancelReasonLabel == cancelReasonLabel));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,number,status,statusLabel,createdAt,paymentMethodLabel,paymentStatus,subtotal,shippingFee,discount,discountLabel,couponCode,total,currency,const DeepCollectionEquality().hash(items),shipping,const DeepCollectionEquality().hash(timeline),trackingNumber,trackingUrl,carrierStatus,awaitingCall,callbackAt,canCancel,canReorder,canReview,canSubmitReceipt,cancelReasonLabel]);

@override
String toString() {
  return 'OrderDetail(id: $id, number: $number, status: $status, statusLabel: $statusLabel, createdAt: $createdAt, paymentMethodLabel: $paymentMethodLabel, paymentStatus: $paymentStatus, subtotal: $subtotal, shippingFee: $shippingFee, discount: $discount, discountLabel: $discountLabel, couponCode: $couponCode, total: $total, currency: $currency, items: $items, shipping: $shipping, timeline: $timeline, trackingNumber: $trackingNumber, trackingUrl: $trackingUrl, carrierStatus: $carrierStatus, awaitingCall: $awaitingCall, callbackAt: $callbackAt, canCancel: $canCancel, canReorder: $canReorder, canReview: $canReview, canSubmitReceipt: $canSubmitReceipt, cancelReasonLabel: $cancelReasonLabel)';
}


}

/// @nodoc
abstract mixin class $OrderDetailCopyWith<$Res>  {
  factory $OrderDetailCopyWith(OrderDetail value, $Res Function(OrderDetail) _then) = _$OrderDetailCopyWithImpl;
@useResult
$Res call({
 String id, String number, OrderStatus status, String statusLabel, DateTime createdAt, String paymentMethodLabel, String paymentStatus, double subtotal, double shippingFee, double discount, String discountLabel, String couponCode, double total, String currency, List<OrderLine> items, OrderShipping shipping, List<TimelineStep> timeline, String trackingNumber, String? trackingUrl, String carrierStatus, bool awaitingCall, DateTime? callbackAt, bool canCancel, bool canReorder, bool canReview, bool canSubmitReceipt, String cancelReasonLabel
});


$OrderShippingCopyWith<$Res> get shipping;

}
/// @nodoc
class _$OrderDetailCopyWithImpl<$Res>
    implements $OrderDetailCopyWith<$Res> {
  _$OrderDetailCopyWithImpl(this._self, this._then);

  final OrderDetail _self;
  final $Res Function(OrderDetail) _then;

/// Create a copy of OrderDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? status = null,Object? statusLabel = null,Object? createdAt = null,Object? paymentMethodLabel = null,Object? paymentStatus = null,Object? subtotal = null,Object? shippingFee = null,Object? discount = null,Object? discountLabel = null,Object? couponCode = null,Object? total = null,Object? currency = null,Object? items = null,Object? shipping = null,Object? timeline = null,Object? trackingNumber = null,Object? trackingUrl = freezed,Object? carrierStatus = null,Object? awaitingCall = null,Object? callbackAt = freezed,Object? canCancel = null,Object? canReorder = null,Object? canReview = null,Object? canSubmitReceipt = null,Object? cancelReasonLabel = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,statusLabel: null == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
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
as List<OrderLine>,shipping: null == shipping ? _self.shipping : shipping // ignore: cast_nullable_to_non_nullable
as OrderShipping,timeline: null == timeline ? _self.timeline : timeline // ignore: cast_nullable_to_non_nullable
as List<TimelineStep>,trackingNumber: null == trackingNumber ? _self.trackingNumber : trackingNumber // ignore: cast_nullable_to_non_nullable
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
/// Create a copy of OrderDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderShippingCopyWith<$Res> get shipping {
  
  return $OrderShippingCopyWith<$Res>(_self.shipping, (value) {
    return _then(_self.copyWith(shipping: value));
  });
}
}


/// Adds pattern-matching-related methods to [OrderDetail].
extension OrderDetailPatterns on OrderDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderDetail value)  $default,){
final _that = this;
switch (_that) {
case _OrderDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderDetail value)?  $default,){
final _that = this;
switch (_that) {
case _OrderDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String number,  OrderStatus status,  String statusLabel,  DateTime createdAt,  String paymentMethodLabel,  String paymentStatus,  double subtotal,  double shippingFee,  double discount,  String discountLabel,  String couponCode,  double total,  String currency,  List<OrderLine> items,  OrderShipping shipping,  List<TimelineStep> timeline,  String trackingNumber,  String? trackingUrl,  String carrierStatus,  bool awaitingCall,  DateTime? callbackAt,  bool canCancel,  bool canReorder,  bool canReview,  bool canSubmitReceipt,  String cancelReasonLabel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderDetail() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String number,  OrderStatus status,  String statusLabel,  DateTime createdAt,  String paymentMethodLabel,  String paymentStatus,  double subtotal,  double shippingFee,  double discount,  String discountLabel,  String couponCode,  double total,  String currency,  List<OrderLine> items,  OrderShipping shipping,  List<TimelineStep> timeline,  String trackingNumber,  String? trackingUrl,  String carrierStatus,  bool awaitingCall,  DateTime? callbackAt,  bool canCancel,  bool canReorder,  bool canReview,  bool canSubmitReceipt,  String cancelReasonLabel)  $default,) {final _that = this;
switch (_that) {
case _OrderDetail():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String number,  OrderStatus status,  String statusLabel,  DateTime createdAt,  String paymentMethodLabel,  String paymentStatus,  double subtotal,  double shippingFee,  double discount,  String discountLabel,  String couponCode,  double total,  String currency,  List<OrderLine> items,  OrderShipping shipping,  List<TimelineStep> timeline,  String trackingNumber,  String? trackingUrl,  String carrierStatus,  bool awaitingCall,  DateTime? callbackAt,  bool canCancel,  bool canReorder,  bool canReview,  bool canSubmitReceipt,  String cancelReasonLabel)?  $default,) {final _that = this;
switch (_that) {
case _OrderDetail() when $default != null:
return $default(_that.id,_that.number,_that.status,_that.statusLabel,_that.createdAt,_that.paymentMethodLabel,_that.paymentStatus,_that.subtotal,_that.shippingFee,_that.discount,_that.discountLabel,_that.couponCode,_that.total,_that.currency,_that.items,_that.shipping,_that.timeline,_that.trackingNumber,_that.trackingUrl,_that.carrierStatus,_that.awaitingCall,_that.callbackAt,_that.canCancel,_that.canReorder,_that.canReview,_that.canSubmitReceipt,_that.cancelReasonLabel);case _:
  return null;

}
}

}

/// @nodoc


class _OrderDetail extends OrderDetail {
  const _OrderDetail({required this.id, required this.number, required this.status, this.statusLabel = '', required this.createdAt, this.paymentMethodLabel = '', this.paymentStatus = '', required this.subtotal, required this.shippingFee, this.discount = 0, this.discountLabel = '', this.couponCode = '', required this.total, this.currency = 'DZD', final  List<OrderLine> items = const [], this.shipping = const OrderShipping(), final  List<TimelineStep> timeline = const [], this.trackingNumber = '', this.trackingUrl, this.carrierStatus = '', this.awaitingCall = false, this.callbackAt, this.canCancel = false, this.canReorder = false, this.canReview = false, this.canSubmitReceipt = false, this.cancelReasonLabel = ''}): _items = items,_timeline = timeline,super._();
  

@override final  String id;
@override final  String number;
@override final  OrderStatus status;
@override@JsonKey() final  String statusLabel;
@override final  DateTime createdAt;
@override@JsonKey() final  String paymentMethodLabel;
@override@JsonKey() final  String paymentStatus;
@override final  double subtotal;
@override final  double shippingFee;
@override@JsonKey() final  double discount;
@override@JsonKey() final  String discountLabel;
@override@JsonKey() final  String couponCode;
@override final  double total;
@override@JsonKey() final  String currency;
 final  List<OrderLine> _items;
@override@JsonKey() List<OrderLine> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey() final  OrderShipping shipping;
 final  List<TimelineStep> _timeline;
@override@JsonKey() List<TimelineStep> get timeline {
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

/// Create a copy of OrderDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderDetailCopyWith<_OrderDetail> get copyWith => __$OrderDetailCopyWithImpl<_OrderDetail>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderDetail&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusLabel, statusLabel) || other.statusLabel == statusLabel)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.paymentMethodLabel, paymentMethodLabel) || other.paymentMethodLabel == paymentMethodLabel)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.shippingFee, shippingFee) || other.shippingFee == shippingFee)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.discountLabel, discountLabel) || other.discountLabel == discountLabel)&&(identical(other.couponCode, couponCode) || other.couponCode == couponCode)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.shipping, shipping) || other.shipping == shipping)&&const DeepCollectionEquality().equals(other._timeline, _timeline)&&(identical(other.trackingNumber, trackingNumber) || other.trackingNumber == trackingNumber)&&(identical(other.trackingUrl, trackingUrl) || other.trackingUrl == trackingUrl)&&(identical(other.carrierStatus, carrierStatus) || other.carrierStatus == carrierStatus)&&(identical(other.awaitingCall, awaitingCall) || other.awaitingCall == awaitingCall)&&(identical(other.callbackAt, callbackAt) || other.callbackAt == callbackAt)&&(identical(other.canCancel, canCancel) || other.canCancel == canCancel)&&(identical(other.canReorder, canReorder) || other.canReorder == canReorder)&&(identical(other.canReview, canReview) || other.canReview == canReview)&&(identical(other.canSubmitReceipt, canSubmitReceipt) || other.canSubmitReceipt == canSubmitReceipt)&&(identical(other.cancelReasonLabel, cancelReasonLabel) || other.cancelReasonLabel == cancelReasonLabel));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,number,status,statusLabel,createdAt,paymentMethodLabel,paymentStatus,subtotal,shippingFee,discount,discountLabel,couponCode,total,currency,const DeepCollectionEquality().hash(_items),shipping,const DeepCollectionEquality().hash(_timeline),trackingNumber,trackingUrl,carrierStatus,awaitingCall,callbackAt,canCancel,canReorder,canReview,canSubmitReceipt,cancelReasonLabel]);

@override
String toString() {
  return 'OrderDetail(id: $id, number: $number, status: $status, statusLabel: $statusLabel, createdAt: $createdAt, paymentMethodLabel: $paymentMethodLabel, paymentStatus: $paymentStatus, subtotal: $subtotal, shippingFee: $shippingFee, discount: $discount, discountLabel: $discountLabel, couponCode: $couponCode, total: $total, currency: $currency, items: $items, shipping: $shipping, timeline: $timeline, trackingNumber: $trackingNumber, trackingUrl: $trackingUrl, carrierStatus: $carrierStatus, awaitingCall: $awaitingCall, callbackAt: $callbackAt, canCancel: $canCancel, canReorder: $canReorder, canReview: $canReview, canSubmitReceipt: $canSubmitReceipt, cancelReasonLabel: $cancelReasonLabel)';
}


}

/// @nodoc
abstract mixin class _$OrderDetailCopyWith<$Res> implements $OrderDetailCopyWith<$Res> {
  factory _$OrderDetailCopyWith(_OrderDetail value, $Res Function(_OrderDetail) _then) = __$OrderDetailCopyWithImpl;
@override @useResult
$Res call({
 String id, String number, OrderStatus status, String statusLabel, DateTime createdAt, String paymentMethodLabel, String paymentStatus, double subtotal, double shippingFee, double discount, String discountLabel, String couponCode, double total, String currency, List<OrderLine> items, OrderShipping shipping, List<TimelineStep> timeline, String trackingNumber, String? trackingUrl, String carrierStatus, bool awaitingCall, DateTime? callbackAt, bool canCancel, bool canReorder, bool canReview, bool canSubmitReceipt, String cancelReasonLabel
});


@override $OrderShippingCopyWith<$Res> get shipping;

}
/// @nodoc
class __$OrderDetailCopyWithImpl<$Res>
    implements _$OrderDetailCopyWith<$Res> {
  __$OrderDetailCopyWithImpl(this._self, this._then);

  final _OrderDetail _self;
  final $Res Function(_OrderDetail) _then;

/// Create a copy of OrderDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? status = null,Object? statusLabel = null,Object? createdAt = null,Object? paymentMethodLabel = null,Object? paymentStatus = null,Object? subtotal = null,Object? shippingFee = null,Object? discount = null,Object? discountLabel = null,Object? couponCode = null,Object? total = null,Object? currency = null,Object? items = null,Object? shipping = null,Object? timeline = null,Object? trackingNumber = null,Object? trackingUrl = freezed,Object? carrierStatus = null,Object? awaitingCall = null,Object? callbackAt = freezed,Object? canCancel = null,Object? canReorder = null,Object? canReview = null,Object? canSubmitReceipt = null,Object? cancelReasonLabel = null,}) {
  return _then(_OrderDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,statusLabel: null == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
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
as List<OrderLine>,shipping: null == shipping ? _self.shipping : shipping // ignore: cast_nullable_to_non_nullable
as OrderShipping,timeline: null == timeline ? _self._timeline : timeline // ignore: cast_nullable_to_non_nullable
as List<TimelineStep>,trackingNumber: null == trackingNumber ? _self.trackingNumber : trackingNumber // ignore: cast_nullable_to_non_nullable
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

/// Create a copy of OrderDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderShippingCopyWith<$Res> get shipping {
  
  return $OrderShippingCopyWith<$Res>(_self.shipping, (value) {
    return _then(_self.copyWith(shipping: value));
  });
}
}

/// @nodoc
mixin _$ReorderResult {

 int get addedCount; List<String> get skipped;
/// Create a copy of ReorderResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReorderResultCopyWith<ReorderResult> get copyWith => _$ReorderResultCopyWithImpl<ReorderResult>(this as ReorderResult, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReorderResult&&(identical(other.addedCount, addedCount) || other.addedCount == addedCount)&&const DeepCollectionEquality().equals(other.skipped, skipped));
}


@override
int get hashCode => Object.hash(runtimeType,addedCount,const DeepCollectionEquality().hash(skipped));

@override
String toString() {
  return 'ReorderResult(addedCount: $addedCount, skipped: $skipped)';
}


}

/// @nodoc
abstract mixin class $ReorderResultCopyWith<$Res>  {
  factory $ReorderResultCopyWith(ReorderResult value, $Res Function(ReorderResult) _then) = _$ReorderResultCopyWithImpl;
@useResult
$Res call({
 int addedCount, List<String> skipped
});




}
/// @nodoc
class _$ReorderResultCopyWithImpl<$Res>
    implements $ReorderResultCopyWith<$Res> {
  _$ReorderResultCopyWithImpl(this._self, this._then);

  final ReorderResult _self;
  final $Res Function(ReorderResult) _then;

/// Create a copy of ReorderResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? addedCount = null,Object? skipped = null,}) {
  return _then(_self.copyWith(
addedCount: null == addedCount ? _self.addedCount : addedCount // ignore: cast_nullable_to_non_nullable
as int,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ReorderResult].
extension ReorderResultPatterns on ReorderResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReorderResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReorderResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReorderResult value)  $default,){
final _that = this;
switch (_that) {
case _ReorderResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReorderResult value)?  $default,){
final _that = this;
switch (_that) {
case _ReorderResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int addedCount,  List<String> skipped)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReorderResult() when $default != null:
return $default(_that.addedCount,_that.skipped);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int addedCount,  List<String> skipped)  $default,) {final _that = this;
switch (_that) {
case _ReorderResult():
return $default(_that.addedCount,_that.skipped);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int addedCount,  List<String> skipped)?  $default,) {final _that = this;
switch (_that) {
case _ReorderResult() when $default != null:
return $default(_that.addedCount,_that.skipped);case _:
  return null;

}
}

}

/// @nodoc


class _ReorderResult implements ReorderResult {
  const _ReorderResult({required this.addedCount, final  List<String> skipped = const []}): _skipped = skipped;
  

@override final  int addedCount;
 final  List<String> _skipped;
@override@JsonKey() List<String> get skipped {
  if (_skipped is EqualUnmodifiableListView) return _skipped;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_skipped);
}


/// Create a copy of ReorderResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReorderResultCopyWith<_ReorderResult> get copyWith => __$ReorderResultCopyWithImpl<_ReorderResult>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReorderResult&&(identical(other.addedCount, addedCount) || other.addedCount == addedCount)&&const DeepCollectionEquality().equals(other._skipped, _skipped));
}


@override
int get hashCode => Object.hash(runtimeType,addedCount,const DeepCollectionEquality().hash(_skipped));

@override
String toString() {
  return 'ReorderResult(addedCount: $addedCount, skipped: $skipped)';
}


}

/// @nodoc
abstract mixin class _$ReorderResultCopyWith<$Res> implements $ReorderResultCopyWith<$Res> {
  factory _$ReorderResultCopyWith(_ReorderResult value, $Res Function(_ReorderResult) _then) = __$ReorderResultCopyWithImpl;
@override @useResult
$Res call({
 int addedCount, List<String> skipped
});




}
/// @nodoc
class __$ReorderResultCopyWithImpl<$Res>
    implements _$ReorderResultCopyWith<$Res> {
  __$ReorderResultCopyWithImpl(this._self, this._then);

  final _ReorderResult _self;
  final $Res Function(_ReorderResult) _then;

/// Create a copy of ReorderResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? addedCount = null,Object? skipped = null,}) {
  return _then(_ReorderResult(
addedCount: null == addedCount ? _self.addedCount : addedCount // ignore: cast_nullable_to_non_nullable
as int,skipped: null == skipped ? _self._skipped : skipped // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
