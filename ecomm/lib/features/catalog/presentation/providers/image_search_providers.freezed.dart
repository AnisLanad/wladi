// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'image_search_providers.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ImageSearchState {

/// Dernière photo choisie (aperçu et « Réessayer »).
 PickedPhoto? get photo; ImageSearchPhase get phase; ImageSearchResult? get result; String? get errorMessage; String? get errorCode;/// Quota renvoyé par la dernière recherche ; `null` : celui des réglages.
 ImageSearchQuota? get quota;
/// Create a copy of ImageSearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageSearchStateCopyWith<ImageSearchState> get copyWith => _$ImageSearchStateCopyWithImpl<ImageSearchState>(this as ImageSearchState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageSearchState&&(identical(other.photo, photo) || other.photo == photo)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.result, result) || other.result == result)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.quota, quota) || other.quota == quota));
}


@override
int get hashCode => Object.hash(runtimeType,photo,phase,result,errorMessage,errorCode,quota);

@override
String toString() {
  return 'ImageSearchState(photo: $photo, phase: $phase, result: $result, errorMessage: $errorMessage, errorCode: $errorCode, quota: $quota)';
}


}

/// @nodoc
abstract mixin class $ImageSearchStateCopyWith<$Res>  {
  factory $ImageSearchStateCopyWith(ImageSearchState value, $Res Function(ImageSearchState) _then) = _$ImageSearchStateCopyWithImpl;
@useResult
$Res call({
 PickedPhoto? photo, ImageSearchPhase phase, ImageSearchResult? result, String? errorMessage, String? errorCode, ImageSearchQuota? quota
});


$ImageSearchResultCopyWith<$Res>? get result;$ImageSearchQuotaCopyWith<$Res>? get quota;

}
/// @nodoc
class _$ImageSearchStateCopyWithImpl<$Res>
    implements $ImageSearchStateCopyWith<$Res> {
  _$ImageSearchStateCopyWithImpl(this._self, this._then);

  final ImageSearchState _self;
  final $Res Function(ImageSearchState) _then;

/// Create a copy of ImageSearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? photo = freezed,Object? phase = null,Object? result = freezed,Object? errorMessage = freezed,Object? errorCode = freezed,Object? quota = freezed,}) {
  return _then(_self.copyWith(
photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as PickedPhoto?,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as ImageSearchPhase,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as ImageSearchResult?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,quota: freezed == quota ? _self.quota : quota // ignore: cast_nullable_to_non_nullable
as ImageSearchQuota?,
  ));
}
/// Create a copy of ImageSearchState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageSearchResultCopyWith<$Res>? get result {
    if (_self.result == null) {
    return null;
  }

  return $ImageSearchResultCopyWith<$Res>(_self.result!, (value) {
    return _then(_self.copyWith(result: value));
  });
}/// Create a copy of ImageSearchState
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


/// Adds pattern-matching-related methods to [ImageSearchState].
extension ImageSearchStatePatterns on ImageSearchState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImageSearchState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImageSearchState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImageSearchState value)  $default,){
final _that = this;
switch (_that) {
case _ImageSearchState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImageSearchState value)?  $default,){
final _that = this;
switch (_that) {
case _ImageSearchState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PickedPhoto? photo,  ImageSearchPhase phase,  ImageSearchResult? result,  String? errorMessage,  String? errorCode,  ImageSearchQuota? quota)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImageSearchState() when $default != null:
return $default(_that.photo,_that.phase,_that.result,_that.errorMessage,_that.errorCode,_that.quota);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PickedPhoto? photo,  ImageSearchPhase phase,  ImageSearchResult? result,  String? errorMessage,  String? errorCode,  ImageSearchQuota? quota)  $default,) {final _that = this;
switch (_that) {
case _ImageSearchState():
return $default(_that.photo,_that.phase,_that.result,_that.errorMessage,_that.errorCode,_that.quota);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PickedPhoto? photo,  ImageSearchPhase phase,  ImageSearchResult? result,  String? errorMessage,  String? errorCode,  ImageSearchQuota? quota)?  $default,) {final _that = this;
switch (_that) {
case _ImageSearchState() when $default != null:
return $default(_that.photo,_that.phase,_that.result,_that.errorMessage,_that.errorCode,_that.quota);case _:
  return null;

}
}

}

/// @nodoc


class _ImageSearchState extends ImageSearchState {
  const _ImageSearchState({this.photo, this.phase = ImageSearchPhase.idle, this.result, this.errorMessage, this.errorCode, this.quota}): super._();
  

/// Dernière photo choisie (aperçu et « Réessayer »).
@override final  PickedPhoto? photo;
@override@JsonKey() final  ImageSearchPhase phase;
@override final  ImageSearchResult? result;
@override final  String? errorMessage;
@override final  String? errorCode;
/// Quota renvoyé par la dernière recherche ; `null` : celui des réglages.
@override final  ImageSearchQuota? quota;

/// Create a copy of ImageSearchState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImageSearchStateCopyWith<_ImageSearchState> get copyWith => __$ImageSearchStateCopyWithImpl<_ImageSearchState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImageSearchState&&(identical(other.photo, photo) || other.photo == photo)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.result, result) || other.result == result)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.quota, quota) || other.quota == quota));
}


@override
int get hashCode => Object.hash(runtimeType,photo,phase,result,errorMessage,errorCode,quota);

@override
String toString() {
  return 'ImageSearchState(photo: $photo, phase: $phase, result: $result, errorMessage: $errorMessage, errorCode: $errorCode, quota: $quota)';
}


}

/// @nodoc
abstract mixin class _$ImageSearchStateCopyWith<$Res> implements $ImageSearchStateCopyWith<$Res> {
  factory _$ImageSearchStateCopyWith(_ImageSearchState value, $Res Function(_ImageSearchState) _then) = __$ImageSearchStateCopyWithImpl;
@override @useResult
$Res call({
 PickedPhoto? photo, ImageSearchPhase phase, ImageSearchResult? result, String? errorMessage, String? errorCode, ImageSearchQuota? quota
});


@override $ImageSearchResultCopyWith<$Res>? get result;@override $ImageSearchQuotaCopyWith<$Res>? get quota;

}
/// @nodoc
class __$ImageSearchStateCopyWithImpl<$Res>
    implements _$ImageSearchStateCopyWith<$Res> {
  __$ImageSearchStateCopyWithImpl(this._self, this._then);

  final _ImageSearchState _self;
  final $Res Function(_ImageSearchState) _then;

/// Create a copy of ImageSearchState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? photo = freezed,Object? phase = null,Object? result = freezed,Object? errorMessage = freezed,Object? errorCode = freezed,Object? quota = freezed,}) {
  return _then(_ImageSearchState(
photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as PickedPhoto?,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as ImageSearchPhase,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as ImageSearchResult?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,quota: freezed == quota ? _self.quota : quota // ignore: cast_nullable_to_non_nullable
as ImageSearchQuota?,
  ));
}

/// Create a copy of ImageSearchState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImageSearchResultCopyWith<$Res>? get result {
    if (_self.result == null) {
    return null;
  }

  return $ImageSearchResultCopyWith<$Res>(_self.result!, (value) {
    return _then(_self.copyWith(result: value));
  });
}/// Create a copy of ImageSearchState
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
