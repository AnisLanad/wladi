// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'delivery_selection_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DeliverySelection {

 String? get addressId; DeliveryMode get mode; int? get stopdeskId; String? get stopdeskName;
/// Create a copy of DeliverySelection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeliverySelectionCopyWith<DeliverySelection> get copyWith => _$DeliverySelectionCopyWithImpl<DeliverySelection>(this as DeliverySelection, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeliverySelection&&(identical(other.addressId, addressId) || other.addressId == addressId)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.stopdeskId, stopdeskId) || other.stopdeskId == stopdeskId)&&(identical(other.stopdeskName, stopdeskName) || other.stopdeskName == stopdeskName));
}


@override
int get hashCode => Object.hash(runtimeType,addressId,mode,stopdeskId,stopdeskName);

@override
String toString() {
  return 'DeliverySelection(addressId: $addressId, mode: $mode, stopdeskId: $stopdeskId, stopdeskName: $stopdeskName)';
}


}

/// @nodoc
abstract mixin class $DeliverySelectionCopyWith<$Res>  {
  factory $DeliverySelectionCopyWith(DeliverySelection value, $Res Function(DeliverySelection) _then) = _$DeliverySelectionCopyWithImpl;
@useResult
$Res call({
 String? addressId, DeliveryMode mode, int? stopdeskId, String? stopdeskName
});




}
/// @nodoc
class _$DeliverySelectionCopyWithImpl<$Res>
    implements $DeliverySelectionCopyWith<$Res> {
  _$DeliverySelectionCopyWithImpl(this._self, this._then);

  final DeliverySelection _self;
  final $Res Function(DeliverySelection) _then;

/// Create a copy of DeliverySelection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? addressId = freezed,Object? mode = null,Object? stopdeskId = freezed,Object? stopdeskName = freezed,}) {
  return _then(_self.copyWith(
addressId: freezed == addressId ? _self.addressId : addressId // ignore: cast_nullable_to_non_nullable
as String?,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as DeliveryMode,stopdeskId: freezed == stopdeskId ? _self.stopdeskId : stopdeskId // ignore: cast_nullable_to_non_nullable
as int?,stopdeskName: freezed == stopdeskName ? _self.stopdeskName : stopdeskName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeliverySelection].
extension DeliverySelectionPatterns on DeliverySelection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeliverySelection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeliverySelection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeliverySelection value)  $default,){
final _that = this;
switch (_that) {
case _DeliverySelection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeliverySelection value)?  $default,){
final _that = this;
switch (_that) {
case _DeliverySelection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? addressId,  DeliveryMode mode,  int? stopdeskId,  String? stopdeskName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeliverySelection() when $default != null:
return $default(_that.addressId,_that.mode,_that.stopdeskId,_that.stopdeskName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? addressId,  DeliveryMode mode,  int? stopdeskId,  String? stopdeskName)  $default,) {final _that = this;
switch (_that) {
case _DeliverySelection():
return $default(_that.addressId,_that.mode,_that.stopdeskId,_that.stopdeskName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? addressId,  DeliveryMode mode,  int? stopdeskId,  String? stopdeskName)?  $default,) {final _that = this;
switch (_that) {
case _DeliverySelection() when $default != null:
return $default(_that.addressId,_that.mode,_that.stopdeskId,_that.stopdeskName);case _:
  return null;

}
}

}

/// @nodoc


class _DeliverySelection implements DeliverySelection {
  const _DeliverySelection({this.addressId, this.mode = DeliveryMode.home, this.stopdeskId, this.stopdeskName});
  

@override final  String? addressId;
@override@JsonKey() final  DeliveryMode mode;
@override final  int? stopdeskId;
@override final  String? stopdeskName;

/// Create a copy of DeliverySelection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeliverySelectionCopyWith<_DeliverySelection> get copyWith => __$DeliverySelectionCopyWithImpl<_DeliverySelection>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeliverySelection&&(identical(other.addressId, addressId) || other.addressId == addressId)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.stopdeskId, stopdeskId) || other.stopdeskId == stopdeskId)&&(identical(other.stopdeskName, stopdeskName) || other.stopdeskName == stopdeskName));
}


@override
int get hashCode => Object.hash(runtimeType,addressId,mode,stopdeskId,stopdeskName);

@override
String toString() {
  return 'DeliverySelection(addressId: $addressId, mode: $mode, stopdeskId: $stopdeskId, stopdeskName: $stopdeskName)';
}


}

/// @nodoc
abstract mixin class _$DeliverySelectionCopyWith<$Res> implements $DeliverySelectionCopyWith<$Res> {
  factory _$DeliverySelectionCopyWith(_DeliverySelection value, $Res Function(_DeliverySelection) _then) = __$DeliverySelectionCopyWithImpl;
@override @useResult
$Res call({
 String? addressId, DeliveryMode mode, int? stopdeskId, String? stopdeskName
});




}
/// @nodoc
class __$DeliverySelectionCopyWithImpl<$Res>
    implements _$DeliverySelectionCopyWith<$Res> {
  __$DeliverySelectionCopyWithImpl(this._self, this._then);

  final _DeliverySelection _self;
  final $Res Function(_DeliverySelection) _then;

/// Create a copy of DeliverySelection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? addressId = freezed,Object? mode = null,Object? stopdeskId = freezed,Object? stopdeskName = freezed,}) {
  return _then(_DeliverySelection(
addressId: freezed == addressId ? _self.addressId : addressId // ignore: cast_nullable_to_non_nullable
as String?,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as DeliveryMode,stopdeskId: freezed == stopdeskId ? _self.stopdeskId : stopdeskId // ignore: cast_nullable_to_non_nullable
as int?,stopdeskName: freezed == stopdeskName ? _self.stopdeskName : stopdeskName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
