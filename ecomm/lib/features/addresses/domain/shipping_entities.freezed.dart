// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shipping_entities.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShippingOption {

 DeliveryMode get mode; double get fee; double get baseFee; bool get isFree;/// « 2-4 » (jours ouvrés).
 String get deliveryDays;
/// Create a copy of ShippingOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShippingOptionCopyWith<ShippingOption> get copyWith => _$ShippingOptionCopyWithImpl<ShippingOption>(this as ShippingOption, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShippingOption&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.fee, fee) || other.fee == fee)&&(identical(other.baseFee, baseFee) || other.baseFee == baseFee)&&(identical(other.isFree, isFree) || other.isFree == isFree)&&(identical(other.deliveryDays, deliveryDays) || other.deliveryDays == deliveryDays));
}


@override
int get hashCode => Object.hash(runtimeType,mode,fee,baseFee,isFree,deliveryDays);

@override
String toString() {
  return 'ShippingOption(mode: $mode, fee: $fee, baseFee: $baseFee, isFree: $isFree, deliveryDays: $deliveryDays)';
}


}

/// @nodoc
abstract mixin class $ShippingOptionCopyWith<$Res>  {
  factory $ShippingOptionCopyWith(ShippingOption value, $Res Function(ShippingOption) _then) = _$ShippingOptionCopyWithImpl;
@useResult
$Res call({
 DeliveryMode mode, double fee, double baseFee, bool isFree, String deliveryDays
});




}
/// @nodoc
class _$ShippingOptionCopyWithImpl<$Res>
    implements $ShippingOptionCopyWith<$Res> {
  _$ShippingOptionCopyWithImpl(this._self, this._then);

  final ShippingOption _self;
  final $Res Function(ShippingOption) _then;

/// Create a copy of ShippingOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? fee = null,Object? baseFee = null,Object? isFree = null,Object? deliveryDays = null,}) {
  return _then(_self.copyWith(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as DeliveryMode,fee: null == fee ? _self.fee : fee // ignore: cast_nullable_to_non_nullable
as double,baseFee: null == baseFee ? _self.baseFee : baseFee // ignore: cast_nullable_to_non_nullable
as double,isFree: null == isFree ? _self.isFree : isFree // ignore: cast_nullable_to_non_nullable
as bool,deliveryDays: null == deliveryDays ? _self.deliveryDays : deliveryDays // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ShippingOption].
extension ShippingOptionPatterns on ShippingOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShippingOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShippingOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShippingOption value)  $default,){
final _that = this;
switch (_that) {
case _ShippingOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShippingOption value)?  $default,){
final _that = this;
switch (_that) {
case _ShippingOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DeliveryMode mode,  double fee,  double baseFee,  bool isFree,  String deliveryDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShippingOption() when $default != null:
return $default(_that.mode,_that.fee,_that.baseFee,_that.isFree,_that.deliveryDays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DeliveryMode mode,  double fee,  double baseFee,  bool isFree,  String deliveryDays)  $default,) {final _that = this;
switch (_that) {
case _ShippingOption():
return $default(_that.mode,_that.fee,_that.baseFee,_that.isFree,_that.deliveryDays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DeliveryMode mode,  double fee,  double baseFee,  bool isFree,  String deliveryDays)?  $default,) {final _that = this;
switch (_that) {
case _ShippingOption() when $default != null:
return $default(_that.mode,_that.fee,_that.baseFee,_that.isFree,_that.deliveryDays);case _:
  return null;

}
}

}

/// @nodoc


class _ShippingOption extends ShippingOption {
  const _ShippingOption({required this.mode, required this.fee, required this.baseFee, this.isFree = false, required this.deliveryDays}): super._();
  

@override final  DeliveryMode mode;
@override final  double fee;
@override final  double baseFee;
@override@JsonKey() final  bool isFree;
/// « 2-4 » (jours ouvrés).
@override final  String deliveryDays;

/// Create a copy of ShippingOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShippingOptionCopyWith<_ShippingOption> get copyWith => __$ShippingOptionCopyWithImpl<_ShippingOption>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShippingOption&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.fee, fee) || other.fee == fee)&&(identical(other.baseFee, baseFee) || other.baseFee == baseFee)&&(identical(other.isFree, isFree) || other.isFree == isFree)&&(identical(other.deliveryDays, deliveryDays) || other.deliveryDays == deliveryDays));
}


@override
int get hashCode => Object.hash(runtimeType,mode,fee,baseFee,isFree,deliveryDays);

@override
String toString() {
  return 'ShippingOption(mode: $mode, fee: $fee, baseFee: $baseFee, isFree: $isFree, deliveryDays: $deliveryDays)';
}


}

/// @nodoc
abstract mixin class _$ShippingOptionCopyWith<$Res> implements $ShippingOptionCopyWith<$Res> {
  factory _$ShippingOptionCopyWith(_ShippingOption value, $Res Function(_ShippingOption) _then) = __$ShippingOptionCopyWithImpl;
@override @useResult
$Res call({
 DeliveryMode mode, double fee, double baseFee, bool isFree, String deliveryDays
});




}
/// @nodoc
class __$ShippingOptionCopyWithImpl<$Res>
    implements _$ShippingOptionCopyWith<$Res> {
  __$ShippingOptionCopyWithImpl(this._self, this._then);

  final _ShippingOption _self;
  final $Res Function(_ShippingOption) _then;

/// Create a copy of ShippingOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? fee = null,Object? baseFee = null,Object? isFree = null,Object? deliveryDays = null,}) {
  return _then(_ShippingOption(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as DeliveryMode,fee: null == fee ? _self.fee : fee // ignore: cast_nullable_to_non_nullable
as double,baseFee: null == baseFee ? _self.baseFee : baseFee // ignore: cast_nullable_to_non_nullable
as double,isFree: null == isFree ? _self.isFree : isFree // ignore: cast_nullable_to_non_nullable
as bool,deliveryDays: null == deliveryDays ? _self.deliveryDays : deliveryDays // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ShippingQuote {

 int get wilayaCode; List<ShippingOption> get options; double? get freeDeliveryFrom; String get currency;
/// Create a copy of ShippingQuote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShippingQuoteCopyWith<ShippingQuote> get copyWith => _$ShippingQuoteCopyWithImpl<ShippingQuote>(this as ShippingQuote, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShippingQuote&&(identical(other.wilayaCode, wilayaCode) || other.wilayaCode == wilayaCode)&&const DeepCollectionEquality().equals(other.options, options)&&(identical(other.freeDeliveryFrom, freeDeliveryFrom) || other.freeDeliveryFrom == freeDeliveryFrom)&&(identical(other.currency, currency) || other.currency == currency));
}


@override
int get hashCode => Object.hash(runtimeType,wilayaCode,const DeepCollectionEquality().hash(options),freeDeliveryFrom,currency);

@override
String toString() {
  return 'ShippingQuote(wilayaCode: $wilayaCode, options: $options, freeDeliveryFrom: $freeDeliveryFrom, currency: $currency)';
}


}

/// @nodoc
abstract mixin class $ShippingQuoteCopyWith<$Res>  {
  factory $ShippingQuoteCopyWith(ShippingQuote value, $Res Function(ShippingQuote) _then) = _$ShippingQuoteCopyWithImpl;
@useResult
$Res call({
 int wilayaCode, List<ShippingOption> options, double? freeDeliveryFrom, String currency
});




}
/// @nodoc
class _$ShippingQuoteCopyWithImpl<$Res>
    implements $ShippingQuoteCopyWith<$Res> {
  _$ShippingQuoteCopyWithImpl(this._self, this._then);

  final ShippingQuote _self;
  final $Res Function(ShippingQuote) _then;

/// Create a copy of ShippingQuote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? wilayaCode = null,Object? options = null,Object? freeDeliveryFrom = freezed,Object? currency = null,}) {
  return _then(_self.copyWith(
wilayaCode: null == wilayaCode ? _self.wilayaCode : wilayaCode // ignore: cast_nullable_to_non_nullable
as int,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<ShippingOption>,freeDeliveryFrom: freezed == freeDeliveryFrom ? _self.freeDeliveryFrom : freeDeliveryFrom // ignore: cast_nullable_to_non_nullable
as double?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ShippingQuote].
extension ShippingQuotePatterns on ShippingQuote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShippingQuote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShippingQuote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShippingQuote value)  $default,){
final _that = this;
switch (_that) {
case _ShippingQuote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShippingQuote value)?  $default,){
final _that = this;
switch (_that) {
case _ShippingQuote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int wilayaCode,  List<ShippingOption> options,  double? freeDeliveryFrom,  String currency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShippingQuote() when $default != null:
return $default(_that.wilayaCode,_that.options,_that.freeDeliveryFrom,_that.currency);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int wilayaCode,  List<ShippingOption> options,  double? freeDeliveryFrom,  String currency)  $default,) {final _that = this;
switch (_that) {
case _ShippingQuote():
return $default(_that.wilayaCode,_that.options,_that.freeDeliveryFrom,_that.currency);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int wilayaCode,  List<ShippingOption> options,  double? freeDeliveryFrom,  String currency)?  $default,) {final _that = this;
switch (_that) {
case _ShippingQuote() when $default != null:
return $default(_that.wilayaCode,_that.options,_that.freeDeliveryFrom,_that.currency);case _:
  return null;

}
}

}

/// @nodoc


class _ShippingQuote extends ShippingQuote {
  const _ShippingQuote({required this.wilayaCode, required final  List<ShippingOption> options, this.freeDeliveryFrom, this.currency = 'DZD'}): _options = options,super._();
  

@override final  int wilayaCode;
 final  List<ShippingOption> _options;
@override List<ShippingOption> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

@override final  double? freeDeliveryFrom;
@override@JsonKey() final  String currency;

/// Create a copy of ShippingQuote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShippingQuoteCopyWith<_ShippingQuote> get copyWith => __$ShippingQuoteCopyWithImpl<_ShippingQuote>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShippingQuote&&(identical(other.wilayaCode, wilayaCode) || other.wilayaCode == wilayaCode)&&const DeepCollectionEquality().equals(other._options, _options)&&(identical(other.freeDeliveryFrom, freeDeliveryFrom) || other.freeDeliveryFrom == freeDeliveryFrom)&&(identical(other.currency, currency) || other.currency == currency));
}


@override
int get hashCode => Object.hash(runtimeType,wilayaCode,const DeepCollectionEquality().hash(_options),freeDeliveryFrom,currency);

@override
String toString() {
  return 'ShippingQuote(wilayaCode: $wilayaCode, options: $options, freeDeliveryFrom: $freeDeliveryFrom, currency: $currency)';
}


}

/// @nodoc
abstract mixin class _$ShippingQuoteCopyWith<$Res> implements $ShippingQuoteCopyWith<$Res> {
  factory _$ShippingQuoteCopyWith(_ShippingQuote value, $Res Function(_ShippingQuote) _then) = __$ShippingQuoteCopyWithImpl;
@override @useResult
$Res call({
 int wilayaCode, List<ShippingOption> options, double? freeDeliveryFrom, String currency
});




}
/// @nodoc
class __$ShippingQuoteCopyWithImpl<$Res>
    implements _$ShippingQuoteCopyWith<$Res> {
  __$ShippingQuoteCopyWithImpl(this._self, this._then);

  final _ShippingQuote _self;
  final $Res Function(_ShippingQuote) _then;

/// Create a copy of ShippingQuote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? wilayaCode = null,Object? options = null,Object? freeDeliveryFrom = freezed,Object? currency = null,}) {
  return _then(_ShippingQuote(
wilayaCode: null == wilayaCode ? _self.wilayaCode : wilayaCode // ignore: cast_nullable_to_non_nullable
as int,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<ShippingOption>,freeDeliveryFrom: freezed == freeDeliveryFrom ? _self.freeDeliveryFrom : freeDeliveryFrom // ignore: cast_nullable_to_non_nullable
as double?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ShippingInfo {

 ShippingOption get home; ShippingOption get stopdesk; double? get freeDeliveryFrom; String get carrier;
/// Create a copy of ShippingInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShippingInfoCopyWith<ShippingInfo> get copyWith => _$ShippingInfoCopyWithImpl<ShippingInfo>(this as ShippingInfo, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShippingInfo&&(identical(other.home, home) || other.home == home)&&(identical(other.stopdesk, stopdesk) || other.stopdesk == stopdesk)&&(identical(other.freeDeliveryFrom, freeDeliveryFrom) || other.freeDeliveryFrom == freeDeliveryFrom)&&(identical(other.carrier, carrier) || other.carrier == carrier));
}


@override
int get hashCode => Object.hash(runtimeType,home,stopdesk,freeDeliveryFrom,carrier);

@override
String toString() {
  return 'ShippingInfo(home: $home, stopdesk: $stopdesk, freeDeliveryFrom: $freeDeliveryFrom, carrier: $carrier)';
}


}

/// @nodoc
abstract mixin class $ShippingInfoCopyWith<$Res>  {
  factory $ShippingInfoCopyWith(ShippingInfo value, $Res Function(ShippingInfo) _then) = _$ShippingInfoCopyWithImpl;
@useResult
$Res call({
 ShippingOption home, ShippingOption stopdesk, double? freeDeliveryFrom, String carrier
});


$ShippingOptionCopyWith<$Res> get home;$ShippingOptionCopyWith<$Res> get stopdesk;

}
/// @nodoc
class _$ShippingInfoCopyWithImpl<$Res>
    implements $ShippingInfoCopyWith<$Res> {
  _$ShippingInfoCopyWithImpl(this._self, this._then);

  final ShippingInfo _self;
  final $Res Function(ShippingInfo) _then;

/// Create a copy of ShippingInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? home = null,Object? stopdesk = null,Object? freeDeliveryFrom = freezed,Object? carrier = null,}) {
  return _then(_self.copyWith(
home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as ShippingOption,stopdesk: null == stopdesk ? _self.stopdesk : stopdesk // ignore: cast_nullable_to_non_nullable
as ShippingOption,freeDeliveryFrom: freezed == freeDeliveryFrom ? _self.freeDeliveryFrom : freeDeliveryFrom // ignore: cast_nullable_to_non_nullable
as double?,carrier: null == carrier ? _self.carrier : carrier // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of ShippingInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShippingOptionCopyWith<$Res> get home {
  
  return $ShippingOptionCopyWith<$Res>(_self.home, (value) {
    return _then(_self.copyWith(home: value));
  });
}/// Create a copy of ShippingInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShippingOptionCopyWith<$Res> get stopdesk {
  
  return $ShippingOptionCopyWith<$Res>(_self.stopdesk, (value) {
    return _then(_self.copyWith(stopdesk: value));
  });
}
}


/// Adds pattern-matching-related methods to [ShippingInfo].
extension ShippingInfoPatterns on ShippingInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShippingInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShippingInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShippingInfo value)  $default,){
final _that = this;
switch (_that) {
case _ShippingInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShippingInfo value)?  $default,){
final _that = this;
switch (_that) {
case _ShippingInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ShippingOption home,  ShippingOption stopdesk,  double? freeDeliveryFrom,  String carrier)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShippingInfo() when $default != null:
return $default(_that.home,_that.stopdesk,_that.freeDeliveryFrom,_that.carrier);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ShippingOption home,  ShippingOption stopdesk,  double? freeDeliveryFrom,  String carrier)  $default,) {final _that = this;
switch (_that) {
case _ShippingInfo():
return $default(_that.home,_that.stopdesk,_that.freeDeliveryFrom,_that.carrier);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ShippingOption home,  ShippingOption stopdesk,  double? freeDeliveryFrom,  String carrier)?  $default,) {final _that = this;
switch (_that) {
case _ShippingInfo() when $default != null:
return $default(_that.home,_that.stopdesk,_that.freeDeliveryFrom,_that.carrier);case _:
  return null;

}
}

}

/// @nodoc


class _ShippingInfo implements ShippingInfo {
  const _ShippingInfo({required this.home, required this.stopdesk, this.freeDeliveryFrom, this.carrier = 'Yalidine'});
  

@override final  ShippingOption home;
@override final  ShippingOption stopdesk;
@override final  double? freeDeliveryFrom;
@override@JsonKey() final  String carrier;

/// Create a copy of ShippingInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShippingInfoCopyWith<_ShippingInfo> get copyWith => __$ShippingInfoCopyWithImpl<_ShippingInfo>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShippingInfo&&(identical(other.home, home) || other.home == home)&&(identical(other.stopdesk, stopdesk) || other.stopdesk == stopdesk)&&(identical(other.freeDeliveryFrom, freeDeliveryFrom) || other.freeDeliveryFrom == freeDeliveryFrom)&&(identical(other.carrier, carrier) || other.carrier == carrier));
}


@override
int get hashCode => Object.hash(runtimeType,home,stopdesk,freeDeliveryFrom,carrier);

@override
String toString() {
  return 'ShippingInfo(home: $home, stopdesk: $stopdesk, freeDeliveryFrom: $freeDeliveryFrom, carrier: $carrier)';
}


}

/// @nodoc
abstract mixin class _$ShippingInfoCopyWith<$Res> implements $ShippingInfoCopyWith<$Res> {
  factory _$ShippingInfoCopyWith(_ShippingInfo value, $Res Function(_ShippingInfo) _then) = __$ShippingInfoCopyWithImpl;
@override @useResult
$Res call({
 ShippingOption home, ShippingOption stopdesk, double? freeDeliveryFrom, String carrier
});


@override $ShippingOptionCopyWith<$Res> get home;@override $ShippingOptionCopyWith<$Res> get stopdesk;

}
/// @nodoc
class __$ShippingInfoCopyWithImpl<$Res>
    implements _$ShippingInfoCopyWith<$Res> {
  __$ShippingInfoCopyWithImpl(this._self, this._then);

  final _ShippingInfo _self;
  final $Res Function(_ShippingInfo) _then;

/// Create a copy of ShippingInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? home = null,Object? stopdesk = null,Object? freeDeliveryFrom = freezed,Object? carrier = null,}) {
  return _then(_ShippingInfo(
home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as ShippingOption,stopdesk: null == stopdesk ? _self.stopdesk : stopdesk // ignore: cast_nullable_to_non_nullable
as ShippingOption,freeDeliveryFrom: freezed == freeDeliveryFrom ? _self.freeDeliveryFrom : freeDeliveryFrom // ignore: cast_nullable_to_non_nullable
as double?,carrier: null == carrier ? _self.carrier : carrier // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of ShippingInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShippingOptionCopyWith<$Res> get home {
  
  return $ShippingOptionCopyWith<$Res>(_self.home, (value) {
    return _then(_self.copyWith(home: value));
  });
}/// Create a copy of ShippingInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShippingOptionCopyWith<$Res> get stopdesk {
  
  return $ShippingOptionCopyWith<$Res>(_self.stopdesk, (value) {
    return _then(_self.copyWith(stopdesk: value));
  });
}
}

/// @nodoc
mixin _$Stopdesk {

 int get id; String get name; String get address; String get commune;
/// Create a copy of Stopdesk
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StopdeskCopyWith<Stopdesk> get copyWith => _$StopdeskCopyWithImpl<Stopdesk>(this as Stopdesk, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Stopdesk&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.commune, commune) || other.commune == commune));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,address,commune);

@override
String toString() {
  return 'Stopdesk(id: $id, name: $name, address: $address, commune: $commune)';
}


}

/// @nodoc
abstract mixin class $StopdeskCopyWith<$Res>  {
  factory $StopdeskCopyWith(Stopdesk value, $Res Function(Stopdesk) _then) = _$StopdeskCopyWithImpl;
@useResult
$Res call({
 int id, String name, String address, String commune
});




}
/// @nodoc
class _$StopdeskCopyWithImpl<$Res>
    implements $StopdeskCopyWith<$Res> {
  _$StopdeskCopyWithImpl(this._self, this._then);

  final Stopdesk _self;
  final $Res Function(Stopdesk) _then;

/// Create a copy of Stopdesk
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? address = null,Object? commune = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,commune: null == commune ? _self.commune : commune // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Stopdesk].
extension StopdeskPatterns on Stopdesk {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Stopdesk value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Stopdesk() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Stopdesk value)  $default,){
final _that = this;
switch (_that) {
case _Stopdesk():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Stopdesk value)?  $default,){
final _that = this;
switch (_that) {
case _Stopdesk() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String address,  String commune)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Stopdesk() when $default != null:
return $default(_that.id,_that.name,_that.address,_that.commune);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String address,  String commune)  $default,) {final _that = this;
switch (_that) {
case _Stopdesk():
return $default(_that.id,_that.name,_that.address,_that.commune);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String address,  String commune)?  $default,) {final _that = this;
switch (_that) {
case _Stopdesk() when $default != null:
return $default(_that.id,_that.name,_that.address,_that.commune);case _:
  return null;

}
}

}

/// @nodoc


class _Stopdesk implements Stopdesk {
  const _Stopdesk({required this.id, required this.name, this.address = '', this.commune = ''});
  

@override final  int id;
@override final  String name;
@override@JsonKey() final  String address;
@override@JsonKey() final  String commune;

/// Create a copy of Stopdesk
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StopdeskCopyWith<_Stopdesk> get copyWith => __$StopdeskCopyWithImpl<_Stopdesk>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Stopdesk&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.commune, commune) || other.commune == commune));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,address,commune);

@override
String toString() {
  return 'Stopdesk(id: $id, name: $name, address: $address, commune: $commune)';
}


}

/// @nodoc
abstract mixin class _$StopdeskCopyWith<$Res> implements $StopdeskCopyWith<$Res> {
  factory _$StopdeskCopyWith(_Stopdesk value, $Res Function(_Stopdesk) _then) = __$StopdeskCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String address, String commune
});




}
/// @nodoc
class __$StopdeskCopyWithImpl<$Res>
    implements _$StopdeskCopyWith<$Res> {
  __$StopdeskCopyWithImpl(this._self, this._then);

  final _Stopdesk _self;
  final $Res Function(_Stopdesk) _then;

/// Create a copy of Stopdesk
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? address = null,Object? commune = null,}) {
  return _then(_Stopdesk(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,commune: null == commune ? _self.commune : commune // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$StopdeskList {

 List<Stopdesk> get items; bool get available;
/// Create a copy of StopdeskList
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StopdeskListCopyWith<StopdeskList> get copyWith => _$StopdeskListCopyWithImpl<StopdeskList>(this as StopdeskList, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StopdeskList&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.available, available) || other.available == available));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),available);

@override
String toString() {
  return 'StopdeskList(items: $items, available: $available)';
}


}

/// @nodoc
abstract mixin class $StopdeskListCopyWith<$Res>  {
  factory $StopdeskListCopyWith(StopdeskList value, $Res Function(StopdeskList) _then) = _$StopdeskListCopyWithImpl;
@useResult
$Res call({
 List<Stopdesk> items, bool available
});




}
/// @nodoc
class _$StopdeskListCopyWithImpl<$Res>
    implements $StopdeskListCopyWith<$Res> {
  _$StopdeskListCopyWithImpl(this._self, this._then);

  final StopdeskList _self;
  final $Res Function(StopdeskList) _then;

/// Create a copy of StopdeskList
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? available = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<Stopdesk>,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [StopdeskList].
extension StopdeskListPatterns on StopdeskList {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StopdeskList value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StopdeskList() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StopdeskList value)  $default,){
final _that = this;
switch (_that) {
case _StopdeskList():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StopdeskList value)?  $default,){
final _that = this;
switch (_that) {
case _StopdeskList() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Stopdesk> items,  bool available)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StopdeskList() when $default != null:
return $default(_that.items,_that.available);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Stopdesk> items,  bool available)  $default,) {final _that = this;
switch (_that) {
case _StopdeskList():
return $default(_that.items,_that.available);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Stopdesk> items,  bool available)?  $default,) {final _that = this;
switch (_that) {
case _StopdeskList() when $default != null:
return $default(_that.items,_that.available);case _:
  return null;

}
}

}

/// @nodoc


class _StopdeskList implements StopdeskList {
  const _StopdeskList({required final  List<Stopdesk> items, this.available = false}): _items = items;
  

 final  List<Stopdesk> _items;
@override List<Stopdesk> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey() final  bool available;

/// Create a copy of StopdeskList
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StopdeskListCopyWith<_StopdeskList> get copyWith => __$StopdeskListCopyWithImpl<_StopdeskList>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StopdeskList&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.available, available) || other.available == available));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),available);

@override
String toString() {
  return 'StopdeskList(items: $items, available: $available)';
}


}

/// @nodoc
abstract mixin class _$StopdeskListCopyWith<$Res> implements $StopdeskListCopyWith<$Res> {
  factory _$StopdeskListCopyWith(_StopdeskList value, $Res Function(_StopdeskList) _then) = __$StopdeskListCopyWithImpl;
@override @useResult
$Res call({
 List<Stopdesk> items, bool available
});




}
/// @nodoc
class __$StopdeskListCopyWithImpl<$Res>
    implements _$StopdeskListCopyWith<$Res> {
  __$StopdeskListCopyWithImpl(this._self, this._then);

  final _StopdeskList _self;
  final $Res Function(_StopdeskList) _then;

/// Create a copy of StopdeskList
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? available = null,}) {
  return _then(_StopdeskList(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Stopdesk>,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
