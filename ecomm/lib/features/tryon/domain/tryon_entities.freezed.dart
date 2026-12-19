// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tryon_entities.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TryOnCandidate {

 String get productId; String get name; TryOnSlot get slot; String? get imageUrl;
/// Create a copy of TryOnCandidate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TryOnCandidateCopyWith<TryOnCandidate> get copyWith => _$TryOnCandidateCopyWithImpl<TryOnCandidate>(this as TryOnCandidate, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TryOnCandidate&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.name, name) || other.name == name)&&(identical(other.slot, slot) || other.slot == slot)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}


@override
int get hashCode => Object.hash(runtimeType,productId,name,slot,imageUrl);

@override
String toString() {
  return 'TryOnCandidate(productId: $productId, name: $name, slot: $slot, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class $TryOnCandidateCopyWith<$Res>  {
  factory $TryOnCandidateCopyWith(TryOnCandidate value, $Res Function(TryOnCandidate) _then) = _$TryOnCandidateCopyWithImpl;
@useResult
$Res call({
 String productId, String name, TryOnSlot slot, String? imageUrl
});




}
/// @nodoc
class _$TryOnCandidateCopyWithImpl<$Res>
    implements $TryOnCandidateCopyWith<$Res> {
  _$TryOnCandidateCopyWithImpl(this._self, this._then);

  final TryOnCandidate _self;
  final $Res Function(TryOnCandidate) _then;

/// Create a copy of TryOnCandidate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? name = null,Object? slot = null,Object? imageUrl = freezed,}) {
  return _then(_self.copyWith(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slot: null == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as TryOnSlot,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TryOnCandidate].
extension TryOnCandidatePatterns on TryOnCandidate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TryOnCandidate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TryOnCandidate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TryOnCandidate value)  $default,){
final _that = this;
switch (_that) {
case _TryOnCandidate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TryOnCandidate value)?  $default,){
final _that = this;
switch (_that) {
case _TryOnCandidate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String productId,  String name,  TryOnSlot slot,  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TryOnCandidate() when $default != null:
return $default(_that.productId,_that.name,_that.slot,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String productId,  String name,  TryOnSlot slot,  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _TryOnCandidate():
return $default(_that.productId,_that.name,_that.slot,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String productId,  String name,  TryOnSlot slot,  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _TryOnCandidate() when $default != null:
return $default(_that.productId,_that.name,_that.slot,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc


class _TryOnCandidate implements TryOnCandidate {
  const _TryOnCandidate({required this.productId, required this.name, required this.slot, this.imageUrl});
  

@override final  String productId;
@override final  String name;
@override final  TryOnSlot slot;
@override final  String? imageUrl;

/// Create a copy of TryOnCandidate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TryOnCandidateCopyWith<_TryOnCandidate> get copyWith => __$TryOnCandidateCopyWithImpl<_TryOnCandidate>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TryOnCandidate&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.name, name) || other.name == name)&&(identical(other.slot, slot) || other.slot == slot)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}


@override
int get hashCode => Object.hash(runtimeType,productId,name,slot,imageUrl);

@override
String toString() {
  return 'TryOnCandidate(productId: $productId, name: $name, slot: $slot, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$TryOnCandidateCopyWith<$Res> implements $TryOnCandidateCopyWith<$Res> {
  factory _$TryOnCandidateCopyWith(_TryOnCandidate value, $Res Function(_TryOnCandidate) _then) = __$TryOnCandidateCopyWithImpl;
@override @useResult
$Res call({
 String productId, String name, TryOnSlot slot, String? imageUrl
});




}
/// @nodoc
class __$TryOnCandidateCopyWithImpl<$Res>
    implements _$TryOnCandidateCopyWith<$Res> {
  __$TryOnCandidateCopyWithImpl(this._self, this._then);

  final _TryOnCandidate _self;
  final $Res Function(_TryOnCandidate) _then;

/// Create a copy of TryOnCandidate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? name = null,Object? slot = null,Object? imageUrl = freezed,}) {
  return _then(_TryOnCandidate(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slot: null == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as TryOnSlot,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$TryOnMannequin {

 String get ageRange; String get label; String? get imageUrl;
/// Create a copy of TryOnMannequin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TryOnMannequinCopyWith<TryOnMannequin> get copyWith => _$TryOnMannequinCopyWithImpl<TryOnMannequin>(this as TryOnMannequin, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TryOnMannequin&&(identical(other.ageRange, ageRange) || other.ageRange == ageRange)&&(identical(other.label, label) || other.label == label)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}


@override
int get hashCode => Object.hash(runtimeType,ageRange,label,imageUrl);

@override
String toString() {
  return 'TryOnMannequin(ageRange: $ageRange, label: $label, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class $TryOnMannequinCopyWith<$Res>  {
  factory $TryOnMannequinCopyWith(TryOnMannequin value, $Res Function(TryOnMannequin) _then) = _$TryOnMannequinCopyWithImpl;
@useResult
$Res call({
 String ageRange, String label, String? imageUrl
});




}
/// @nodoc
class _$TryOnMannequinCopyWithImpl<$Res>
    implements $TryOnMannequinCopyWith<$Res> {
  _$TryOnMannequinCopyWithImpl(this._self, this._then);

  final TryOnMannequin _self;
  final $Res Function(TryOnMannequin) _then;

/// Create a copy of TryOnMannequin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ageRange = null,Object? label = null,Object? imageUrl = freezed,}) {
  return _then(_self.copyWith(
ageRange: null == ageRange ? _self.ageRange : ageRange // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TryOnMannequin].
extension TryOnMannequinPatterns on TryOnMannequin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TryOnMannequin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TryOnMannequin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TryOnMannequin value)  $default,){
final _that = this;
switch (_that) {
case _TryOnMannequin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TryOnMannequin value)?  $default,){
final _that = this;
switch (_that) {
case _TryOnMannequin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ageRange,  String label,  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TryOnMannequin() when $default != null:
return $default(_that.ageRange,_that.label,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ageRange,  String label,  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _TryOnMannequin():
return $default(_that.ageRange,_that.label,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ageRange,  String label,  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _TryOnMannequin() when $default != null:
return $default(_that.ageRange,_that.label,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc


class _TryOnMannequin implements TryOnMannequin {
  const _TryOnMannequin({required this.ageRange, required this.label, this.imageUrl});
  

@override final  String ageRange;
@override final  String label;
@override final  String? imageUrl;

/// Create a copy of TryOnMannequin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TryOnMannequinCopyWith<_TryOnMannequin> get copyWith => __$TryOnMannequinCopyWithImpl<_TryOnMannequin>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TryOnMannequin&&(identical(other.ageRange, ageRange) || other.ageRange == ageRange)&&(identical(other.label, label) || other.label == label)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}


@override
int get hashCode => Object.hash(runtimeType,ageRange,label,imageUrl);

@override
String toString() {
  return 'TryOnMannequin(ageRange: $ageRange, label: $label, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$TryOnMannequinCopyWith<$Res> implements $TryOnMannequinCopyWith<$Res> {
  factory _$TryOnMannequinCopyWith(_TryOnMannequin value, $Res Function(_TryOnMannequin) _then) = __$TryOnMannequinCopyWithImpl;
@override @useResult
$Res call({
 String ageRange, String label, String? imageUrl
});




}
/// @nodoc
class __$TryOnMannequinCopyWithImpl<$Res>
    implements _$TryOnMannequinCopyWith<$Res> {
  __$TryOnMannequinCopyWithImpl(this._self, this._then);

  final _TryOnMannequin _self;
  final $Res Function(_TryOnMannequin) _then;

/// Create a copy of TryOnMannequin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ageRange = null,Object? label = null,Object? imageUrl = freezed,}) {
  return _then(_TryOnMannequin(
ageRange: null == ageRange ? _self.ageRange : ageRange // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$TryOnQuota {

 int get limit; int get used; int get remaining; DateTime? get resetsAt;
/// Create a copy of TryOnQuota
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TryOnQuotaCopyWith<TryOnQuota> get copyWith => _$TryOnQuotaCopyWithImpl<TryOnQuota>(this as TryOnQuota, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TryOnQuota&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.used, used) || other.used == used)&&(identical(other.remaining, remaining) || other.remaining == remaining)&&(identical(other.resetsAt, resetsAt) || other.resetsAt == resetsAt));
}


@override
int get hashCode => Object.hash(runtimeType,limit,used,remaining,resetsAt);

@override
String toString() {
  return 'TryOnQuota(limit: $limit, used: $used, remaining: $remaining, resetsAt: $resetsAt)';
}


}

/// @nodoc
abstract mixin class $TryOnQuotaCopyWith<$Res>  {
  factory $TryOnQuotaCopyWith(TryOnQuota value, $Res Function(TryOnQuota) _then) = _$TryOnQuotaCopyWithImpl;
@useResult
$Res call({
 int limit, int used, int remaining, DateTime? resetsAt
});




}
/// @nodoc
class _$TryOnQuotaCopyWithImpl<$Res>
    implements $TryOnQuotaCopyWith<$Res> {
  _$TryOnQuotaCopyWithImpl(this._self, this._then);

  final TryOnQuota _self;
  final $Res Function(TryOnQuota) _then;

/// Create a copy of TryOnQuota
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? limit = null,Object? used = null,Object? remaining = null,Object? resetsAt = freezed,}) {
  return _then(_self.copyWith(
limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,used: null == used ? _self.used : used // ignore: cast_nullable_to_non_nullable
as int,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int,resetsAt: freezed == resetsAt ? _self.resetsAt : resetsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [TryOnQuota].
extension TryOnQuotaPatterns on TryOnQuota {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TryOnQuota value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TryOnQuota() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TryOnQuota value)  $default,){
final _that = this;
switch (_that) {
case _TryOnQuota():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TryOnQuota value)?  $default,){
final _that = this;
switch (_that) {
case _TryOnQuota() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int limit,  int used,  int remaining,  DateTime? resetsAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TryOnQuota() when $default != null:
return $default(_that.limit,_that.used,_that.remaining,_that.resetsAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int limit,  int used,  int remaining,  DateTime? resetsAt)  $default,) {final _that = this;
switch (_that) {
case _TryOnQuota():
return $default(_that.limit,_that.used,_that.remaining,_that.resetsAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int limit,  int used,  int remaining,  DateTime? resetsAt)?  $default,) {final _that = this;
switch (_that) {
case _TryOnQuota() when $default != null:
return $default(_that.limit,_that.used,_that.remaining,_that.resetsAt);case _:
  return null;

}
}

}

/// @nodoc


class _TryOnQuota implements TryOnQuota {
  const _TryOnQuota({required this.limit, required this.used, required this.remaining, this.resetsAt});
  

@override final  int limit;
@override final  int used;
@override final  int remaining;
@override final  DateTime? resetsAt;

/// Create a copy of TryOnQuota
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TryOnQuotaCopyWith<_TryOnQuota> get copyWith => __$TryOnQuotaCopyWithImpl<_TryOnQuota>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TryOnQuota&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.used, used) || other.used == used)&&(identical(other.remaining, remaining) || other.remaining == remaining)&&(identical(other.resetsAt, resetsAt) || other.resetsAt == resetsAt));
}


@override
int get hashCode => Object.hash(runtimeType,limit,used,remaining,resetsAt);

@override
String toString() {
  return 'TryOnQuota(limit: $limit, used: $used, remaining: $remaining, resetsAt: $resetsAt)';
}


}

/// @nodoc
abstract mixin class _$TryOnQuotaCopyWith<$Res> implements $TryOnQuotaCopyWith<$Res> {
  factory _$TryOnQuotaCopyWith(_TryOnQuota value, $Res Function(_TryOnQuota) _then) = __$TryOnQuotaCopyWithImpl;
@override @useResult
$Res call({
 int limit, int used, int remaining, DateTime? resetsAt
});




}
/// @nodoc
class __$TryOnQuotaCopyWithImpl<$Res>
    implements _$TryOnQuotaCopyWith<$Res> {
  __$TryOnQuotaCopyWithImpl(this._self, this._then);

  final _TryOnQuota _self;
  final $Res Function(_TryOnQuota) _then;

/// Create a copy of TryOnQuota
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? limit = null,Object? used = null,Object? remaining = null,Object? resetsAt = freezed,}) {
  return _then(_TryOnQuota(
limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,used: null == used ? _self.used : used // ignore: cast_nullable_to_non_nullable
as int,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int,resetsAt: freezed == resetsAt ? _self.resetsAt : resetsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$TryOnConfig {

 bool get enabled; int get maxItems; List<TryOnMannequin> get mannequins; String get defaultMannequin;/// `null` pour un invité.
 TryOnQuota? get quota;
/// Create a copy of TryOnConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TryOnConfigCopyWith<TryOnConfig> get copyWith => _$TryOnConfigCopyWithImpl<TryOnConfig>(this as TryOnConfig, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TryOnConfig&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.maxItems, maxItems) || other.maxItems == maxItems)&&const DeepCollectionEquality().equals(other.mannequins, mannequins)&&(identical(other.defaultMannequin, defaultMannequin) || other.defaultMannequin == defaultMannequin)&&(identical(other.quota, quota) || other.quota == quota));
}


@override
int get hashCode => Object.hash(runtimeType,enabled,maxItems,const DeepCollectionEquality().hash(mannequins),defaultMannequin,quota);

@override
String toString() {
  return 'TryOnConfig(enabled: $enabled, maxItems: $maxItems, mannequins: $mannequins, defaultMannequin: $defaultMannequin, quota: $quota)';
}


}

/// @nodoc
abstract mixin class $TryOnConfigCopyWith<$Res>  {
  factory $TryOnConfigCopyWith(TryOnConfig value, $Res Function(TryOnConfig) _then) = _$TryOnConfigCopyWithImpl;
@useResult
$Res call({
 bool enabled, int maxItems, List<TryOnMannequin> mannequins, String defaultMannequin, TryOnQuota? quota
});


$TryOnQuotaCopyWith<$Res>? get quota;

}
/// @nodoc
class _$TryOnConfigCopyWithImpl<$Res>
    implements $TryOnConfigCopyWith<$Res> {
  _$TryOnConfigCopyWithImpl(this._self, this._then);

  final TryOnConfig _self;
  final $Res Function(TryOnConfig) _then;

/// Create a copy of TryOnConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? maxItems = null,Object? mannequins = null,Object? defaultMannequin = null,Object? quota = freezed,}) {
  return _then(_self.copyWith(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,maxItems: null == maxItems ? _self.maxItems : maxItems // ignore: cast_nullable_to_non_nullable
as int,mannequins: null == mannequins ? _self.mannequins : mannequins // ignore: cast_nullable_to_non_nullable
as List<TryOnMannequin>,defaultMannequin: null == defaultMannequin ? _self.defaultMannequin : defaultMannequin // ignore: cast_nullable_to_non_nullable
as String,quota: freezed == quota ? _self.quota : quota // ignore: cast_nullable_to_non_nullable
as TryOnQuota?,
  ));
}
/// Create a copy of TryOnConfig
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


/// Adds pattern-matching-related methods to [TryOnConfig].
extension TryOnConfigPatterns on TryOnConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TryOnConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TryOnConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TryOnConfig value)  $default,){
final _that = this;
switch (_that) {
case _TryOnConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TryOnConfig value)?  $default,){
final _that = this;
switch (_that) {
case _TryOnConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  int maxItems,  List<TryOnMannequin> mannequins,  String defaultMannequin,  TryOnQuota? quota)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TryOnConfig() when $default != null:
return $default(_that.enabled,_that.maxItems,_that.mannequins,_that.defaultMannequin,_that.quota);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  int maxItems,  List<TryOnMannequin> mannequins,  String defaultMannequin,  TryOnQuota? quota)  $default,) {final _that = this;
switch (_that) {
case _TryOnConfig():
return $default(_that.enabled,_that.maxItems,_that.mannequins,_that.defaultMannequin,_that.quota);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  int maxItems,  List<TryOnMannequin> mannequins,  String defaultMannequin,  TryOnQuota? quota)?  $default,) {final _that = this;
switch (_that) {
case _TryOnConfig() when $default != null:
return $default(_that.enabled,_that.maxItems,_that.mannequins,_that.defaultMannequin,_that.quota);case _:
  return null;

}
}

}

/// @nodoc


class _TryOnConfig extends TryOnConfig {
  const _TryOnConfig({required this.enabled, this.maxItems = 4, final  List<TryOnMannequin> mannequins = const [], this.defaultMannequin = '6-9', this.quota}): _mannequins = mannequins,super._();
  

@override final  bool enabled;
@override@JsonKey() final  int maxItems;
 final  List<TryOnMannequin> _mannequins;
@override@JsonKey() List<TryOnMannequin> get mannequins {
  if (_mannequins is EqualUnmodifiableListView) return _mannequins;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mannequins);
}

@override@JsonKey() final  String defaultMannequin;
/// `null` pour un invité.
@override final  TryOnQuota? quota;

/// Create a copy of TryOnConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TryOnConfigCopyWith<_TryOnConfig> get copyWith => __$TryOnConfigCopyWithImpl<_TryOnConfig>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TryOnConfig&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.maxItems, maxItems) || other.maxItems == maxItems)&&const DeepCollectionEquality().equals(other._mannequins, _mannequins)&&(identical(other.defaultMannequin, defaultMannequin) || other.defaultMannequin == defaultMannequin)&&(identical(other.quota, quota) || other.quota == quota));
}


@override
int get hashCode => Object.hash(runtimeType,enabled,maxItems,const DeepCollectionEquality().hash(_mannequins),defaultMannequin,quota);

@override
String toString() {
  return 'TryOnConfig(enabled: $enabled, maxItems: $maxItems, mannequins: $mannequins, defaultMannequin: $defaultMannequin, quota: $quota)';
}


}

/// @nodoc
abstract mixin class _$TryOnConfigCopyWith<$Res> implements $TryOnConfigCopyWith<$Res> {
  factory _$TryOnConfigCopyWith(_TryOnConfig value, $Res Function(_TryOnConfig) _then) = __$TryOnConfigCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, int maxItems, List<TryOnMannequin> mannequins, String defaultMannequin, TryOnQuota? quota
});


@override $TryOnQuotaCopyWith<$Res>? get quota;

}
/// @nodoc
class __$TryOnConfigCopyWithImpl<$Res>
    implements _$TryOnConfigCopyWith<$Res> {
  __$TryOnConfigCopyWithImpl(this._self, this._then);

  final _TryOnConfig _self;
  final $Res Function(_TryOnConfig) _then;

/// Create a copy of TryOnConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? maxItems = null,Object? mannequins = null,Object? defaultMannequin = null,Object? quota = freezed,}) {
  return _then(_TryOnConfig(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,maxItems: null == maxItems ? _self.maxItems : maxItems // ignore: cast_nullable_to_non_nullable
as int,mannequins: null == mannequins ? _self._mannequins : mannequins // ignore: cast_nullable_to_non_nullable
as List<TryOnMannequin>,defaultMannequin: null == defaultMannequin ? _self.defaultMannequin : defaultMannequin // ignore: cast_nullable_to_non_nullable
as String,quota: freezed == quota ? _self.quota : quota // ignore: cast_nullable_to_non_nullable
as TryOnQuota?,
  ));
}

/// Create a copy of TryOnConfig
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

/// @nodoc
mixin _$TryOnResult {

 String get id; TryOnStatus get status; String? get imageUrl; String get mannequin; List<String> get productIds; String? get errorCode; String? get errorMessage;/// Signalé par ce client, en attente de traitement.
 bool get reported;/// Renvoyé par `POST /api/tryon` uniquement.
 TryOnQuota? get quota;
/// Create a copy of TryOnResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TryOnResultCopyWith<TryOnResult> get copyWith => _$TryOnResultCopyWithImpl<TryOnResult>(this as TryOnResult, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TryOnResult&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.mannequin, mannequin) || other.mannequin == mannequin)&&const DeepCollectionEquality().equals(other.productIds, productIds)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.reported, reported) || other.reported == reported)&&(identical(other.quota, quota) || other.quota == quota));
}


@override
int get hashCode => Object.hash(runtimeType,id,status,imageUrl,mannequin,const DeepCollectionEquality().hash(productIds),errorCode,errorMessage,reported,quota);

@override
String toString() {
  return 'TryOnResult(id: $id, status: $status, imageUrl: $imageUrl, mannequin: $mannequin, productIds: $productIds, errorCode: $errorCode, errorMessage: $errorMessage, reported: $reported, quota: $quota)';
}


}

/// @nodoc
abstract mixin class $TryOnResultCopyWith<$Res>  {
  factory $TryOnResultCopyWith(TryOnResult value, $Res Function(TryOnResult) _then) = _$TryOnResultCopyWithImpl;
@useResult
$Res call({
 String id, TryOnStatus status, String? imageUrl, String mannequin, List<String> productIds, String? errorCode, String? errorMessage, bool reported, TryOnQuota? quota
});


$TryOnQuotaCopyWith<$Res>? get quota;

}
/// @nodoc
class _$TryOnResultCopyWithImpl<$Res>
    implements $TryOnResultCopyWith<$Res> {
  _$TryOnResultCopyWithImpl(this._self, this._then);

  final TryOnResult _self;
  final $Res Function(TryOnResult) _then;

/// Create a copy of TryOnResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? imageUrl = freezed,Object? mannequin = null,Object? productIds = null,Object? errorCode = freezed,Object? errorMessage = freezed,Object? reported = null,Object? quota = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TryOnStatus,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,mannequin: null == mannequin ? _self.mannequin : mannequin // ignore: cast_nullable_to_non_nullable
as String,productIds: null == productIds ? _self.productIds : productIds // ignore: cast_nullable_to_non_nullable
as List<String>,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,reported: null == reported ? _self.reported : reported // ignore: cast_nullable_to_non_nullable
as bool,quota: freezed == quota ? _self.quota : quota // ignore: cast_nullable_to_non_nullable
as TryOnQuota?,
  ));
}
/// Create a copy of TryOnResult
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


/// Adds pattern-matching-related methods to [TryOnResult].
extension TryOnResultPatterns on TryOnResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TryOnResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TryOnResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TryOnResult value)  $default,){
final _that = this;
switch (_that) {
case _TryOnResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TryOnResult value)?  $default,){
final _that = this;
switch (_that) {
case _TryOnResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  TryOnStatus status,  String? imageUrl,  String mannequin,  List<String> productIds,  String? errorCode,  String? errorMessage,  bool reported,  TryOnQuota? quota)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TryOnResult() when $default != null:
return $default(_that.id,_that.status,_that.imageUrl,_that.mannequin,_that.productIds,_that.errorCode,_that.errorMessage,_that.reported,_that.quota);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  TryOnStatus status,  String? imageUrl,  String mannequin,  List<String> productIds,  String? errorCode,  String? errorMessage,  bool reported,  TryOnQuota? quota)  $default,) {final _that = this;
switch (_that) {
case _TryOnResult():
return $default(_that.id,_that.status,_that.imageUrl,_that.mannequin,_that.productIds,_that.errorCode,_that.errorMessage,_that.reported,_that.quota);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  TryOnStatus status,  String? imageUrl,  String mannequin,  List<String> productIds,  String? errorCode,  String? errorMessage,  bool reported,  TryOnQuota? quota)?  $default,) {final _that = this;
switch (_that) {
case _TryOnResult() when $default != null:
return $default(_that.id,_that.status,_that.imageUrl,_that.mannequin,_that.productIds,_that.errorCode,_that.errorMessage,_that.reported,_that.quota);case _:
  return null;

}
}

}

/// @nodoc


class _TryOnResult implements TryOnResult {
  const _TryOnResult({required this.id, required this.status, this.imageUrl, required this.mannequin, final  List<String> productIds = const [], this.errorCode, this.errorMessage, this.reported = false, this.quota}): _productIds = productIds;
  

@override final  String id;
@override final  TryOnStatus status;
@override final  String? imageUrl;
@override final  String mannequin;
 final  List<String> _productIds;
@override@JsonKey() List<String> get productIds {
  if (_productIds is EqualUnmodifiableListView) return _productIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_productIds);
}

@override final  String? errorCode;
@override final  String? errorMessage;
/// Signalé par ce client, en attente de traitement.
@override@JsonKey() final  bool reported;
/// Renvoyé par `POST /api/tryon` uniquement.
@override final  TryOnQuota? quota;

/// Create a copy of TryOnResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TryOnResultCopyWith<_TryOnResult> get copyWith => __$TryOnResultCopyWithImpl<_TryOnResult>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TryOnResult&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.mannequin, mannequin) || other.mannequin == mannequin)&&const DeepCollectionEquality().equals(other._productIds, _productIds)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.reported, reported) || other.reported == reported)&&(identical(other.quota, quota) || other.quota == quota));
}


@override
int get hashCode => Object.hash(runtimeType,id,status,imageUrl,mannequin,const DeepCollectionEquality().hash(_productIds),errorCode,errorMessage,reported,quota);

@override
String toString() {
  return 'TryOnResult(id: $id, status: $status, imageUrl: $imageUrl, mannequin: $mannequin, productIds: $productIds, errorCode: $errorCode, errorMessage: $errorMessage, reported: $reported, quota: $quota)';
}


}

/// @nodoc
abstract mixin class _$TryOnResultCopyWith<$Res> implements $TryOnResultCopyWith<$Res> {
  factory _$TryOnResultCopyWith(_TryOnResult value, $Res Function(_TryOnResult) _then) = __$TryOnResultCopyWithImpl;
@override @useResult
$Res call({
 String id, TryOnStatus status, String? imageUrl, String mannequin, List<String> productIds, String? errorCode, String? errorMessage, bool reported, TryOnQuota? quota
});


@override $TryOnQuotaCopyWith<$Res>? get quota;

}
/// @nodoc
class __$TryOnResultCopyWithImpl<$Res>
    implements _$TryOnResultCopyWith<$Res> {
  __$TryOnResultCopyWithImpl(this._self, this._then);

  final _TryOnResult _self;
  final $Res Function(_TryOnResult) _then;

/// Create a copy of TryOnResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? imageUrl = freezed,Object? mannequin = null,Object? productIds = null,Object? errorCode = freezed,Object? errorMessage = freezed,Object? reported = null,Object? quota = freezed,}) {
  return _then(_TryOnResult(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TryOnStatus,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,mannequin: null == mannequin ? _self.mannequin : mannequin // ignore: cast_nullable_to_non_nullable
as String,productIds: null == productIds ? _self._productIds : productIds // ignore: cast_nullable_to_non_nullable
as List<String>,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,reported: null == reported ? _self.reported : reported // ignore: cast_nullable_to_non_nullable
as bool,quota: freezed == quota ? _self.quota : quota // ignore: cast_nullable_to_non_nullable
as TryOnQuota?,
  ));
}

/// Create a copy of TryOnResult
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
