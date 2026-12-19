// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tryon_providers.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TryOnState {

/// `null` tant que le client n'a rien modifié : l'écran part des
/// articles cochés dans le panier.
 Map<String, TryOnSlot>? get selection;/// `null` : mannequin par défaut des réglages (âge du premier enfant).
 String? get mannequin; TryOnPhase get phase;/// Rendu affiché (phase `done`) ou en cours (phase `waiting`).
 TryOnResult? get result; String? get errorMessage; String? get errorCode;/// Quota renvoyé par la dernière demande ; `null` : celui des réglages.
 TryOnQuota? get quota;
/// Create a copy of TryOnState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TryOnStateCopyWith<TryOnState> get copyWith => _$TryOnStateCopyWithImpl<TryOnState>(this as TryOnState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TryOnState&&const DeepCollectionEquality().equals(other.selection, selection)&&(identical(other.mannequin, mannequin) || other.mannequin == mannequin)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.result, result) || other.result == result)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.quota, quota) || other.quota == quota));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(selection),mannequin,phase,result,errorMessage,errorCode,quota);

@override
String toString() {
  return 'TryOnState(selection: $selection, mannequin: $mannequin, phase: $phase, result: $result, errorMessage: $errorMessage, errorCode: $errorCode, quota: $quota)';
}


}

/// @nodoc
abstract mixin class $TryOnStateCopyWith<$Res>  {
  factory $TryOnStateCopyWith(TryOnState value, $Res Function(TryOnState) _then) = _$TryOnStateCopyWithImpl;
@useResult
$Res call({
 Map<String, TryOnSlot>? selection, String? mannequin, TryOnPhase phase, TryOnResult? result, String? errorMessage, String? errorCode, TryOnQuota? quota
});


$TryOnResultCopyWith<$Res>? get result;$TryOnQuotaCopyWith<$Res>? get quota;

}
/// @nodoc
class _$TryOnStateCopyWithImpl<$Res>
    implements $TryOnStateCopyWith<$Res> {
  _$TryOnStateCopyWithImpl(this._self, this._then);

  final TryOnState _self;
  final $Res Function(TryOnState) _then;

/// Create a copy of TryOnState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? selection = freezed,Object? mannequin = freezed,Object? phase = null,Object? result = freezed,Object? errorMessage = freezed,Object? errorCode = freezed,Object? quota = freezed,}) {
  return _then(_self.copyWith(
selection: freezed == selection ? _self.selection : selection // ignore: cast_nullable_to_non_nullable
as Map<String, TryOnSlot>?,mannequin: freezed == mannequin ? _self.mannequin : mannequin // ignore: cast_nullable_to_non_nullable
as String?,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as TryOnPhase,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as TryOnResult?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,quota: freezed == quota ? _self.quota : quota // ignore: cast_nullable_to_non_nullable
as TryOnQuota?,
  ));
}
/// Create a copy of TryOnState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TryOnResultCopyWith<$Res>? get result {
    if (_self.result == null) {
    return null;
  }

  return $TryOnResultCopyWith<$Res>(_self.result!, (value) {
    return _then(_self.copyWith(result: value));
  });
}/// Create a copy of TryOnState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TryOnQuotaCopyWith<$Res>? get quota {
    if (_self.quota == null) {
    return null;
  }

  return $TryOnQuotaCopyWith<$Res>(_self.quota!, (value) {
    return _then(_self.copyWith(quota: value));
  });
}
}


/// Adds pattern-matching-related methods to [TryOnState].
extension TryOnStatePatterns on TryOnState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TryOnState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TryOnState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TryOnState value)  $default,){
final _that = this;
switch (_that) {
case _TryOnState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TryOnState value)?  $default,){
final _that = this;
switch (_that) {
case _TryOnState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, TryOnSlot>? selection,  String? mannequin,  TryOnPhase phase,  TryOnResult? result,  String? errorMessage,  String? errorCode,  TryOnQuota? quota)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TryOnState() when $default != null:
return $default(_that.selection,_that.mannequin,_that.phase,_that.result,_that.errorMessage,_that.errorCode,_that.quota);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, TryOnSlot>? selection,  String? mannequin,  TryOnPhase phase,  TryOnResult? result,  String? errorMessage,  String? errorCode,  TryOnQuota? quota)  $default,) {final _that = this;
switch (_that) {
case _TryOnState():
return $default(_that.selection,_that.mannequin,_that.phase,_that.result,_that.errorMessage,_that.errorCode,_that.quota);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, TryOnSlot>? selection,  String? mannequin,  TryOnPhase phase,  TryOnResult? result,  String? errorMessage,  String? errorCode,  TryOnQuota? quota)?  $default,) {final _that = this;
switch (_that) {
case _TryOnState() when $default != null:
return $default(_that.selection,_that.mannequin,_that.phase,_that.result,_that.errorMessage,_that.errorCode,_that.quota);case _:
  return null;

}
}

}

/// @nodoc


class _TryOnState extends TryOnState {
  const _TryOnState({final  Map<String, TryOnSlot>? selection, this.mannequin, this.phase = TryOnPhase.idle, this.result, this.errorMessage, this.errorCode, this.quota}): _selection = selection,super._();
  

/// `null` tant que le client n'a rien modifié : l'écran part des
/// articles cochés dans le panier.
 final  Map<String, TryOnSlot>? _selection;
/// `null` tant que le client n'a rien modifié : l'écran part des
/// articles cochés dans le panier.
@override Map<String, TryOnSlot>? get selection {
  final value = _selection;
  if (value == null) return null;
  if (_selection is EqualUnmodifiableMapView) return _selection;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

/// `null` : mannequin par défaut des réglages (âge du premier enfant).
@override final  String? mannequin;
@override@JsonKey() final  TryOnPhase phase;
/// Rendu affiché (phase `done`) ou en cours (phase `waiting`).
@override final  TryOnResult? result;
@override final  String? errorMessage;
@override final  String? errorCode;
/// Quota renvoyé par la dernière demande ; `null` : celui des réglages.
@override final  TryOnQuota? quota;

/// Create a copy of TryOnState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TryOnStateCopyWith<_TryOnState> get copyWith => __$TryOnStateCopyWithImpl<_TryOnState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TryOnState&&const DeepCollectionEquality().equals(other._selection, _selection)&&(identical(other.mannequin, mannequin) || other.mannequin == mannequin)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.result, result) || other.result == result)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.quota, quota) || other.quota == quota));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_selection),mannequin,phase,result,errorMessage,errorCode,quota);

@override
String toString() {
  return 'TryOnState(selection: $selection, mannequin: $mannequin, phase: $phase, result: $result, errorMessage: $errorMessage, errorCode: $errorCode, quota: $quota)';
}


}

/// @nodoc
abstract mixin class _$TryOnStateCopyWith<$Res> implements $TryOnStateCopyWith<$Res> {
  factory _$TryOnStateCopyWith(_TryOnState value, $Res Function(_TryOnState) _then) = __$TryOnStateCopyWithImpl;
@override @useResult
$Res call({
 Map<String, TryOnSlot>? selection, String? mannequin, TryOnPhase phase, TryOnResult? result, String? errorMessage, String? errorCode, TryOnQuota? quota
});


@override $TryOnResultCopyWith<$Res>? get result;@override $TryOnQuotaCopyWith<$Res>? get quota;

}
/// @nodoc
class __$TryOnStateCopyWithImpl<$Res>
    implements _$TryOnStateCopyWith<$Res> {
  __$TryOnStateCopyWithImpl(this._self, this._then);

  final _TryOnState _self;
  final $Res Function(_TryOnState) _then;

/// Create a copy of TryOnState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? selection = freezed,Object? mannequin = freezed,Object? phase = null,Object? result = freezed,Object? errorMessage = freezed,Object? errorCode = freezed,Object? quota = freezed,}) {
  return _then(_TryOnState(
selection: freezed == selection ? _self._selection : selection // ignore: cast_nullable_to_non_nullable
as Map<String, TryOnSlot>?,mannequin: freezed == mannequin ? _self.mannequin : mannequin // ignore: cast_nullable_to_non_nullable
as String?,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as TryOnPhase,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as TryOnResult?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,quota: freezed == quota ? _self.quota : quota // ignore: cast_nullable_to_non_nullable
as TryOnQuota?,
  ));
}

/// Create a copy of TryOnState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TryOnResultCopyWith<$Res>? get result {
    if (_self.result == null) {
    return null;
  }

  return $TryOnResultCopyWith<$Res>(_self.result!, (value) {
    return _then(_self.copyWith(result: value));
  });
}/// Create a copy of TryOnState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TryOnQuotaCopyWith<$Res>? get quota {
    if (_self.quota == null) {
    return null;
  }

  return $TryOnQuotaCopyWith<$Res>(_self.quota!, (value) {
    return _then(_self.copyWith(quota: value));
  });
}
}

// dart format on
