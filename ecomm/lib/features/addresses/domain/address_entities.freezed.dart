// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'address_entities.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Wilaya {

 int get code; String get name; String get nameAr; bool get isDelivered;
/// Create a copy of Wilaya
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WilayaCopyWith<Wilaya> get copyWith => _$WilayaCopyWithImpl<Wilaya>(this as Wilaya, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Wilaya&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.isDelivered, isDelivered) || other.isDelivered == isDelivered));
}


@override
int get hashCode => Object.hash(runtimeType,code,name,nameAr,isDelivered);

@override
String toString() {
  return 'Wilaya(code: $code, name: $name, nameAr: $nameAr, isDelivered: $isDelivered)';
}


}

/// @nodoc
abstract mixin class $WilayaCopyWith<$Res>  {
  factory $WilayaCopyWith(Wilaya value, $Res Function(Wilaya) _then) = _$WilayaCopyWithImpl;
@useResult
$Res call({
 int code, String name, String nameAr, bool isDelivered
});




}
/// @nodoc
class _$WilayaCopyWithImpl<$Res>
    implements $WilayaCopyWith<$Res> {
  _$WilayaCopyWithImpl(this._self, this._then);

  final Wilaya _self;
  final $Res Function(Wilaya) _then;

/// Create a copy of Wilaya
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? name = null,Object? nameAr = null,Object? isDelivered = null,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,isDelivered: null == isDelivered ? _self.isDelivered : isDelivered // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Wilaya].
extension WilayaPatterns on Wilaya {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Wilaya value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Wilaya() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Wilaya value)  $default,){
final _that = this;
switch (_that) {
case _Wilaya():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Wilaya value)?  $default,){
final _that = this;
switch (_that) {
case _Wilaya() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int code,  String name,  String nameAr,  bool isDelivered)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Wilaya() when $default != null:
return $default(_that.code,_that.name,_that.nameAr,_that.isDelivered);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int code,  String name,  String nameAr,  bool isDelivered)  $default,) {final _that = this;
switch (_that) {
case _Wilaya():
return $default(_that.code,_that.name,_that.nameAr,_that.isDelivered);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int code,  String name,  String nameAr,  bool isDelivered)?  $default,) {final _that = this;
switch (_that) {
case _Wilaya() when $default != null:
return $default(_that.code,_that.name,_that.nameAr,_that.isDelivered);case _:
  return null;

}
}

}

/// @nodoc


class _Wilaya extends Wilaya {
  const _Wilaya({required this.code, required this.name, this.nameAr = '', this.isDelivered = true}): super._();
  

@override final  int code;
@override final  String name;
@override@JsonKey() final  String nameAr;
@override@JsonKey() final  bool isDelivered;

/// Create a copy of Wilaya
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WilayaCopyWith<_Wilaya> get copyWith => __$WilayaCopyWithImpl<_Wilaya>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Wilaya&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.isDelivered, isDelivered) || other.isDelivered == isDelivered));
}


@override
int get hashCode => Object.hash(runtimeType,code,name,nameAr,isDelivered);

@override
String toString() {
  return 'Wilaya(code: $code, name: $name, nameAr: $nameAr, isDelivered: $isDelivered)';
}


}

/// @nodoc
abstract mixin class _$WilayaCopyWith<$Res> implements $WilayaCopyWith<$Res> {
  factory _$WilayaCopyWith(_Wilaya value, $Res Function(_Wilaya) _then) = __$WilayaCopyWithImpl;
@override @useResult
$Res call({
 int code, String name, String nameAr, bool isDelivered
});




}
/// @nodoc
class __$WilayaCopyWithImpl<$Res>
    implements _$WilayaCopyWith<$Res> {
  __$WilayaCopyWithImpl(this._self, this._then);

  final _Wilaya _self;
  final $Res Function(_Wilaya) _then;

/// Create a copy of Wilaya
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? name = null,Object? nameAr = null,Object? isDelivered = null,}) {
  return _then(_Wilaya(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,isDelivered: null == isDelivered ? _self.isDelivered : isDelivered // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$Commune {

 int get id; String get name; String get nameAr;
/// Create a copy of Commune
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommuneCopyWith<Commune> get copyWith => _$CommuneCopyWithImpl<Commune>(this as Commune, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Commune&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,nameAr);

@override
String toString() {
  return 'Commune(id: $id, name: $name, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class $CommuneCopyWith<$Res>  {
  factory $CommuneCopyWith(Commune value, $Res Function(Commune) _then) = _$CommuneCopyWithImpl;
@useResult
$Res call({
 int id, String name, String nameAr
});




}
/// @nodoc
class _$CommuneCopyWithImpl<$Res>
    implements $CommuneCopyWith<$Res> {
  _$CommuneCopyWithImpl(this._self, this._then);

  final Commune _self;
  final $Res Function(Commune) _then;

/// Create a copy of Commune
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? nameAr = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Commune].
extension CommunePatterns on Commune {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Commune value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Commune() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Commune value)  $default,){
final _that = this;
switch (_that) {
case _Commune():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Commune value)?  $default,){
final _that = this;
switch (_that) {
case _Commune() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String nameAr)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Commune() when $default != null:
return $default(_that.id,_that.name,_that.nameAr);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String nameAr)  $default,) {final _that = this;
switch (_that) {
case _Commune():
return $default(_that.id,_that.name,_that.nameAr);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String nameAr)?  $default,) {final _that = this;
switch (_that) {
case _Commune() when $default != null:
return $default(_that.id,_that.name,_that.nameAr);case _:
  return null;

}
}

}

/// @nodoc


class _Commune implements Commune {
  const _Commune({required this.id, required this.name, this.nameAr = ''});
  

@override final  int id;
@override final  String name;
@override@JsonKey() final  String nameAr;

/// Create a copy of Commune
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommuneCopyWith<_Commune> get copyWith => __$CommuneCopyWithImpl<_Commune>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Commune&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,nameAr);

@override
String toString() {
  return 'Commune(id: $id, name: $name, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class _$CommuneCopyWith<$Res> implements $CommuneCopyWith<$Res> {
  factory _$CommuneCopyWith(_Commune value, $Res Function(_Commune) _then) = __$CommuneCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String nameAr
});




}
/// @nodoc
class __$CommuneCopyWithImpl<$Res>
    implements _$CommuneCopyWith<$Res> {
  __$CommuneCopyWithImpl(this._self, this._then);

  final _Commune _self;
  final $Res Function(_Commune) _then;

/// Create a copy of Commune
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? nameAr = null,}) {
  return _then(_Commune(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$Address {

 String get id; String get firstName; String get lastName;/// Format international « +213XXXXXXXXX ».
 String get phone; Wilaya get wilaya; Commune get commune; String get postcode; String get street; bool get isDefault;/// Faux si la wilaya a été exclue de la livraison depuis l'enregistrement.
 bool get isDeliverable;
/// Create a copy of Address
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddressCopyWith<Address> get copyWith => _$AddressCopyWithImpl<Address>(this as Address, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Address&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.wilaya, wilaya) || other.wilaya == wilaya)&&(identical(other.commune, commune) || other.commune == commune)&&(identical(other.postcode, postcode) || other.postcode == postcode)&&(identical(other.street, street) || other.street == street)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault)&&(identical(other.isDeliverable, isDeliverable) || other.isDeliverable == isDeliverable));
}


@override
int get hashCode => Object.hash(runtimeType,id,firstName,lastName,phone,wilaya,commune,postcode,street,isDefault,isDeliverable);

@override
String toString() {
  return 'Address(id: $id, firstName: $firstName, lastName: $lastName, phone: $phone, wilaya: $wilaya, commune: $commune, postcode: $postcode, street: $street, isDefault: $isDefault, isDeliverable: $isDeliverable)';
}


}

/// @nodoc
abstract mixin class $AddressCopyWith<$Res>  {
  factory $AddressCopyWith(Address value, $Res Function(Address) _then) = _$AddressCopyWithImpl;
@useResult
$Res call({
 String id, String firstName, String lastName, String phone, Wilaya wilaya, Commune commune, String postcode, String street, bool isDefault, bool isDeliverable
});


$WilayaCopyWith<$Res> get wilaya;$CommuneCopyWith<$Res> get commune;

}
/// @nodoc
class _$AddressCopyWithImpl<$Res>
    implements $AddressCopyWith<$Res> {
  _$AddressCopyWithImpl(this._self, this._then);

  final Address _self;
  final $Res Function(Address) _then;

/// Create a copy of Address
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? phone = null,Object? wilaya = null,Object? commune = null,Object? postcode = null,Object? street = null,Object? isDefault = null,Object? isDeliverable = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,wilaya: null == wilaya ? _self.wilaya : wilaya // ignore: cast_nullable_to_non_nullable
as Wilaya,commune: null == commune ? _self.commune : commune // ignore: cast_nullable_to_non_nullable
as Commune,postcode: null == postcode ? _self.postcode : postcode // ignore: cast_nullable_to_non_nullable
as String,street: null == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,isDeliverable: null == isDeliverable ? _self.isDeliverable : isDeliverable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of Address
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WilayaCopyWith<$Res> get wilaya {
  
  return $WilayaCopyWith<$Res>(_self.wilaya, (value) {
    return _then(_self.copyWith(wilaya: value));
  });
}/// Create a copy of Address
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CommuneCopyWith<$Res> get commune {
  
  return $CommuneCopyWith<$Res>(_self.commune, (value) {
    return _then(_self.copyWith(commune: value));
  });
}
}


/// Adds pattern-matching-related methods to [Address].
extension AddressPatterns on Address {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Address value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Address() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Address value)  $default,){
final _that = this;
switch (_that) {
case _Address():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Address value)?  $default,){
final _that = this;
switch (_that) {
case _Address() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String firstName,  String lastName,  String phone,  Wilaya wilaya,  Commune commune,  String postcode,  String street,  bool isDefault,  bool isDeliverable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Address() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.phone,_that.wilaya,_that.commune,_that.postcode,_that.street,_that.isDefault,_that.isDeliverable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String firstName,  String lastName,  String phone,  Wilaya wilaya,  Commune commune,  String postcode,  String street,  bool isDefault,  bool isDeliverable)  $default,) {final _that = this;
switch (_that) {
case _Address():
return $default(_that.id,_that.firstName,_that.lastName,_that.phone,_that.wilaya,_that.commune,_that.postcode,_that.street,_that.isDefault,_that.isDeliverable);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String firstName,  String lastName,  String phone,  Wilaya wilaya,  Commune commune,  String postcode,  String street,  bool isDefault,  bool isDeliverable)?  $default,) {final _that = this;
switch (_that) {
case _Address() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.phone,_that.wilaya,_that.commune,_that.postcode,_that.street,_that.isDefault,_that.isDeliverable);case _:
  return null;

}
}

}

/// @nodoc


class _Address extends Address {
  const _Address({required this.id, required this.firstName, required this.lastName, required this.phone, required this.wilaya, required this.commune, required this.postcode, required this.street, this.isDefault = false, this.isDeliverable = true}): super._();
  

@override final  String id;
@override final  String firstName;
@override final  String lastName;
/// Format international « +213XXXXXXXXX ».
@override final  String phone;
@override final  Wilaya wilaya;
@override final  Commune commune;
@override final  String postcode;
@override final  String street;
@override@JsonKey() final  bool isDefault;
/// Faux si la wilaya a été exclue de la livraison depuis l'enregistrement.
@override@JsonKey() final  bool isDeliverable;

/// Create a copy of Address
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddressCopyWith<_Address> get copyWith => __$AddressCopyWithImpl<_Address>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Address&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.wilaya, wilaya) || other.wilaya == wilaya)&&(identical(other.commune, commune) || other.commune == commune)&&(identical(other.postcode, postcode) || other.postcode == postcode)&&(identical(other.street, street) || other.street == street)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault)&&(identical(other.isDeliverable, isDeliverable) || other.isDeliverable == isDeliverable));
}


@override
int get hashCode => Object.hash(runtimeType,id,firstName,lastName,phone,wilaya,commune,postcode,street,isDefault,isDeliverable);

@override
String toString() {
  return 'Address(id: $id, firstName: $firstName, lastName: $lastName, phone: $phone, wilaya: $wilaya, commune: $commune, postcode: $postcode, street: $street, isDefault: $isDefault, isDeliverable: $isDeliverable)';
}


}

/// @nodoc
abstract mixin class _$AddressCopyWith<$Res> implements $AddressCopyWith<$Res> {
  factory _$AddressCopyWith(_Address value, $Res Function(_Address) _then) = __$AddressCopyWithImpl;
@override @useResult
$Res call({
 String id, String firstName, String lastName, String phone, Wilaya wilaya, Commune commune, String postcode, String street, bool isDefault, bool isDeliverable
});


@override $WilayaCopyWith<$Res> get wilaya;@override $CommuneCopyWith<$Res> get commune;

}
/// @nodoc
class __$AddressCopyWithImpl<$Res>
    implements _$AddressCopyWith<$Res> {
  __$AddressCopyWithImpl(this._self, this._then);

  final _Address _self;
  final $Res Function(_Address) _then;

/// Create a copy of Address
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? phone = null,Object? wilaya = null,Object? commune = null,Object? postcode = null,Object? street = null,Object? isDefault = null,Object? isDeliverable = null,}) {
  return _then(_Address(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,wilaya: null == wilaya ? _self.wilaya : wilaya // ignore: cast_nullable_to_non_nullable
as Wilaya,commune: null == commune ? _self.commune : commune // ignore: cast_nullable_to_non_nullable
as Commune,postcode: null == postcode ? _self.postcode : postcode // ignore: cast_nullable_to_non_nullable
as String,street: null == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,isDeliverable: null == isDeliverable ? _self.isDeliverable : isDeliverable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of Address
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WilayaCopyWith<$Res> get wilaya {
  
  return $WilayaCopyWith<$Res>(_self.wilaya, (value) {
    return _then(_self.copyWith(wilaya: value));
  });
}/// Create a copy of Address
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CommuneCopyWith<$Res> get commune {
  
  return $CommuneCopyWith<$Res>(_self.commune, (value) {
    return _then(_self.copyWith(commune: value));
  });
}
}

/// @nodoc
mixin _$AddressDraft {

 String get firstName; String get lastName; String get phone; int get wilayaCode; int get communeId; String get postcode; String get street; bool get isDefault;
/// Create a copy of AddressDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddressDraftCopyWith<AddressDraft> get copyWith => _$AddressDraftCopyWithImpl<AddressDraft>(this as AddressDraft, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddressDraft&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.wilayaCode, wilayaCode) || other.wilayaCode == wilayaCode)&&(identical(other.communeId, communeId) || other.communeId == communeId)&&(identical(other.postcode, postcode) || other.postcode == postcode)&&(identical(other.street, street) || other.street == street)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault));
}


@override
int get hashCode => Object.hash(runtimeType,firstName,lastName,phone,wilayaCode,communeId,postcode,street,isDefault);

@override
String toString() {
  return 'AddressDraft(firstName: $firstName, lastName: $lastName, phone: $phone, wilayaCode: $wilayaCode, communeId: $communeId, postcode: $postcode, street: $street, isDefault: $isDefault)';
}


}

/// @nodoc
abstract mixin class $AddressDraftCopyWith<$Res>  {
  factory $AddressDraftCopyWith(AddressDraft value, $Res Function(AddressDraft) _then) = _$AddressDraftCopyWithImpl;
@useResult
$Res call({
 String firstName, String lastName, String phone, int wilayaCode, int communeId, String postcode, String street, bool isDefault
});




}
/// @nodoc
class _$AddressDraftCopyWithImpl<$Res>
    implements $AddressDraftCopyWith<$Res> {
  _$AddressDraftCopyWithImpl(this._self, this._then);

  final AddressDraft _self;
  final $Res Function(AddressDraft) _then;

/// Create a copy of AddressDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? firstName = null,Object? lastName = null,Object? phone = null,Object? wilayaCode = null,Object? communeId = null,Object? postcode = null,Object? street = null,Object? isDefault = null,}) {
  return _then(_self.copyWith(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,wilayaCode: null == wilayaCode ? _self.wilayaCode : wilayaCode // ignore: cast_nullable_to_non_nullable
as int,communeId: null == communeId ? _self.communeId : communeId // ignore: cast_nullable_to_non_nullable
as int,postcode: null == postcode ? _self.postcode : postcode // ignore: cast_nullable_to_non_nullable
as String,street: null == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AddressDraft].
extension AddressDraftPatterns on AddressDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddressDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddressDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddressDraft value)  $default,){
final _that = this;
switch (_that) {
case _AddressDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddressDraft value)?  $default,){
final _that = this;
switch (_that) {
case _AddressDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String firstName,  String lastName,  String phone,  int wilayaCode,  int communeId,  String postcode,  String street,  bool isDefault)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddressDraft() when $default != null:
return $default(_that.firstName,_that.lastName,_that.phone,_that.wilayaCode,_that.communeId,_that.postcode,_that.street,_that.isDefault);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String firstName,  String lastName,  String phone,  int wilayaCode,  int communeId,  String postcode,  String street,  bool isDefault)  $default,) {final _that = this;
switch (_that) {
case _AddressDraft():
return $default(_that.firstName,_that.lastName,_that.phone,_that.wilayaCode,_that.communeId,_that.postcode,_that.street,_that.isDefault);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String firstName,  String lastName,  String phone,  int wilayaCode,  int communeId,  String postcode,  String street,  bool isDefault)?  $default,) {final _that = this;
switch (_that) {
case _AddressDraft() when $default != null:
return $default(_that.firstName,_that.lastName,_that.phone,_that.wilayaCode,_that.communeId,_that.postcode,_that.street,_that.isDefault);case _:
  return null;

}
}

}

/// @nodoc


class _AddressDraft extends AddressDraft {
  const _AddressDraft({required this.firstName, required this.lastName, required this.phone, required this.wilayaCode, required this.communeId, required this.postcode, required this.street, this.isDefault = false}): super._();
  

@override final  String firstName;
@override final  String lastName;
@override final  String phone;
@override final  int wilayaCode;
@override final  int communeId;
@override final  String postcode;
@override final  String street;
@override@JsonKey() final  bool isDefault;

/// Create a copy of AddressDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddressDraftCopyWith<_AddressDraft> get copyWith => __$AddressDraftCopyWithImpl<_AddressDraft>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddressDraft&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.wilayaCode, wilayaCode) || other.wilayaCode == wilayaCode)&&(identical(other.communeId, communeId) || other.communeId == communeId)&&(identical(other.postcode, postcode) || other.postcode == postcode)&&(identical(other.street, street) || other.street == street)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault));
}


@override
int get hashCode => Object.hash(runtimeType,firstName,lastName,phone,wilayaCode,communeId,postcode,street,isDefault);

@override
String toString() {
  return 'AddressDraft(firstName: $firstName, lastName: $lastName, phone: $phone, wilayaCode: $wilayaCode, communeId: $communeId, postcode: $postcode, street: $street, isDefault: $isDefault)';
}


}

/// @nodoc
abstract mixin class _$AddressDraftCopyWith<$Res> implements $AddressDraftCopyWith<$Res> {
  factory _$AddressDraftCopyWith(_AddressDraft value, $Res Function(_AddressDraft) _then) = __$AddressDraftCopyWithImpl;
@override @useResult
$Res call({
 String firstName, String lastName, String phone, int wilayaCode, int communeId, String postcode, String street, bool isDefault
});




}
/// @nodoc
class __$AddressDraftCopyWithImpl<$Res>
    implements _$AddressDraftCopyWith<$Res> {
  __$AddressDraftCopyWithImpl(this._self, this._then);

  final _AddressDraft _self;
  final $Res Function(_AddressDraft) _then;

/// Create a copy of AddressDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? firstName = null,Object? lastName = null,Object? phone = null,Object? wilayaCode = null,Object? communeId = null,Object? postcode = null,Object? street = null,Object? isDefault = null,}) {
  return _then(_AddressDraft(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,wilayaCode: null == wilayaCode ? _self.wilayaCode : wilayaCode // ignore: cast_nullable_to_non_nullable
as int,communeId: null == communeId ? _self.communeId : communeId // ignore: cast_nullable_to_non_nullable
as int,postcode: null == postcode ? _self.postcode : postcode // ignore: cast_nullable_to_non_nullable
as String,street: null == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
