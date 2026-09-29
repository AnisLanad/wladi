// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'address_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WilayaModel {

 int get code; String get name; String get nameAr; bool get isDelivered;
/// Create a copy of WilayaModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WilayaModelCopyWith<WilayaModel> get copyWith => _$WilayaModelCopyWithImpl<WilayaModel>(this as WilayaModel, _$identity);

  /// Serializes this WilayaModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WilayaModel&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.isDelivered, isDelivered) || other.isDelivered == isDelivered));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,name,nameAr,isDelivered);

@override
String toString() {
  return 'WilayaModel(code: $code, name: $name, nameAr: $nameAr, isDelivered: $isDelivered)';
}


}

/// @nodoc
abstract mixin class $WilayaModelCopyWith<$Res>  {
  factory $WilayaModelCopyWith(WilayaModel value, $Res Function(WilayaModel) _then) = _$WilayaModelCopyWithImpl;
@useResult
$Res call({
 int code, String name, String nameAr, bool isDelivered
});




}
/// @nodoc
class _$WilayaModelCopyWithImpl<$Res>
    implements $WilayaModelCopyWith<$Res> {
  _$WilayaModelCopyWithImpl(this._self, this._then);

  final WilayaModel _self;
  final $Res Function(WilayaModel) _then;

/// Create a copy of WilayaModel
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


/// Adds pattern-matching-related methods to [WilayaModel].
extension WilayaModelPatterns on WilayaModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WilayaModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WilayaModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WilayaModel value)  $default,){
final _that = this;
switch (_that) {
case _WilayaModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WilayaModel value)?  $default,){
final _that = this;
switch (_that) {
case _WilayaModel() when $default != null:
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
case _WilayaModel() when $default != null:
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
case _WilayaModel():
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
case _WilayaModel() when $default != null:
return $default(_that.code,_that.name,_that.nameAr,_that.isDelivered);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _WilayaModel extends WilayaModel {
  const _WilayaModel({required this.code, required this.name, this.nameAr = '', this.isDelivered = true}): super._();
  factory _WilayaModel.fromJson(Map<String, dynamic> json) => _$WilayaModelFromJson(json);

@override final  int code;
@override final  String name;
@override@JsonKey() final  String nameAr;
@override@JsonKey() final  bool isDelivered;

/// Create a copy of WilayaModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WilayaModelCopyWith<_WilayaModel> get copyWith => __$WilayaModelCopyWithImpl<_WilayaModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WilayaModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WilayaModel&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.isDelivered, isDelivered) || other.isDelivered == isDelivered));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,name,nameAr,isDelivered);

@override
String toString() {
  return 'WilayaModel(code: $code, name: $name, nameAr: $nameAr, isDelivered: $isDelivered)';
}


}

/// @nodoc
abstract mixin class _$WilayaModelCopyWith<$Res> implements $WilayaModelCopyWith<$Res> {
  factory _$WilayaModelCopyWith(_WilayaModel value, $Res Function(_WilayaModel) _then) = __$WilayaModelCopyWithImpl;
@override @useResult
$Res call({
 int code, String name, String nameAr, bool isDelivered
});




}
/// @nodoc
class __$WilayaModelCopyWithImpl<$Res>
    implements _$WilayaModelCopyWith<$Res> {
  __$WilayaModelCopyWithImpl(this._self, this._then);

  final _WilayaModel _self;
  final $Res Function(_WilayaModel) _then;

/// Create a copy of WilayaModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? name = null,Object? nameAr = null,Object? isDelivered = null,}) {
  return _then(_WilayaModel(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,isDelivered: null == isDelivered ? _self.isDelivered : isDelivered // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$CommuneModel {

 int get id; String get name; String get nameAr;
/// Create a copy of CommuneModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommuneModelCopyWith<CommuneModel> get copyWith => _$CommuneModelCopyWithImpl<CommuneModel>(this as CommuneModel, _$identity);

  /// Serializes this CommuneModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommuneModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,nameAr);

@override
String toString() {
  return 'CommuneModel(id: $id, name: $name, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class $CommuneModelCopyWith<$Res>  {
  factory $CommuneModelCopyWith(CommuneModel value, $Res Function(CommuneModel) _then) = _$CommuneModelCopyWithImpl;
@useResult
$Res call({
 int id, String name, String nameAr
});




}
/// @nodoc
class _$CommuneModelCopyWithImpl<$Res>
    implements $CommuneModelCopyWith<$Res> {
  _$CommuneModelCopyWithImpl(this._self, this._then);

  final CommuneModel _self;
  final $Res Function(CommuneModel) _then;

/// Create a copy of CommuneModel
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


/// Adds pattern-matching-related methods to [CommuneModel].
extension CommuneModelPatterns on CommuneModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommuneModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommuneModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommuneModel value)  $default,){
final _that = this;
switch (_that) {
case _CommuneModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommuneModel value)?  $default,){
final _that = this;
switch (_that) {
case _CommuneModel() when $default != null:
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
case _CommuneModel() when $default != null:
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
case _CommuneModel():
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
case _CommuneModel() when $default != null:
return $default(_that.id,_that.name,_that.nameAr);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _CommuneModel extends CommuneModel {
  const _CommuneModel({required this.id, required this.name, this.nameAr = ''}): super._();
  factory _CommuneModel.fromJson(Map<String, dynamic> json) => _$CommuneModelFromJson(json);

@override final  int id;
@override final  String name;
@override@JsonKey() final  String nameAr;

/// Create a copy of CommuneModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommuneModelCopyWith<_CommuneModel> get copyWith => __$CommuneModelCopyWithImpl<_CommuneModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CommuneModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommuneModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,nameAr);

@override
String toString() {
  return 'CommuneModel(id: $id, name: $name, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class _$CommuneModelCopyWith<$Res> implements $CommuneModelCopyWith<$Res> {
  factory _$CommuneModelCopyWith(_CommuneModel value, $Res Function(_CommuneModel) _then) = __$CommuneModelCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String nameAr
});




}
/// @nodoc
class __$CommuneModelCopyWithImpl<$Res>
    implements _$CommuneModelCopyWith<$Res> {
  __$CommuneModelCopyWithImpl(this._self, this._then);

  final _CommuneModel _self;
  final $Res Function(_CommuneModel) _then;

/// Create a copy of CommuneModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? nameAr = null,}) {
  return _then(_CommuneModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameAr: null == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AddressModel {

 String get id; String get firstName; String get lastName; String get phone; WilayaModel get wilaya; CommuneModel get commune; String get postcode; String get street; bool get isDefault; bool get isDeliverable;
/// Create a copy of AddressModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddressModelCopyWith<AddressModel> get copyWith => _$AddressModelCopyWithImpl<AddressModel>(this as AddressModel, _$identity);

  /// Serializes this AddressModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddressModel&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.wilaya, wilaya) || other.wilaya == wilaya)&&(identical(other.commune, commune) || other.commune == commune)&&(identical(other.postcode, postcode) || other.postcode == postcode)&&(identical(other.street, street) || other.street == street)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault)&&(identical(other.isDeliverable, isDeliverable) || other.isDeliverable == isDeliverable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,firstName,lastName,phone,wilaya,commune,postcode,street,isDefault,isDeliverable);

@override
String toString() {
  return 'AddressModel(id: $id, firstName: $firstName, lastName: $lastName, phone: $phone, wilaya: $wilaya, commune: $commune, postcode: $postcode, street: $street, isDefault: $isDefault, isDeliverable: $isDeliverable)';
}


}

/// @nodoc
abstract mixin class $AddressModelCopyWith<$Res>  {
  factory $AddressModelCopyWith(AddressModel value, $Res Function(AddressModel) _then) = _$AddressModelCopyWithImpl;
@useResult
$Res call({
 String id, String firstName, String lastName, String phone, WilayaModel wilaya, CommuneModel commune, String postcode, String street, bool isDefault, bool isDeliverable
});


$WilayaModelCopyWith<$Res> get wilaya;$CommuneModelCopyWith<$Res> get commune;

}
/// @nodoc
class _$AddressModelCopyWithImpl<$Res>
    implements $AddressModelCopyWith<$Res> {
  _$AddressModelCopyWithImpl(this._self, this._then);

  final AddressModel _self;
  final $Res Function(AddressModel) _then;

/// Create a copy of AddressModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? phone = null,Object? wilaya = null,Object? commune = null,Object? postcode = null,Object? street = null,Object? isDefault = null,Object? isDeliverable = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,wilaya: null == wilaya ? _self.wilaya : wilaya // ignore: cast_nullable_to_non_nullable
as WilayaModel,commune: null == commune ? _self.commune : commune // ignore: cast_nullable_to_non_nullable
as CommuneModel,postcode: null == postcode ? _self.postcode : postcode // ignore: cast_nullable_to_non_nullable
as String,street: null == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,isDeliverable: null == isDeliverable ? _self.isDeliverable : isDeliverable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of AddressModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WilayaModelCopyWith<$Res> get wilaya {
  
  return $WilayaModelCopyWith<$Res>(_self.wilaya, (value) {
    return _then(_self.copyWith(wilaya: value));
  });
}/// Create a copy of AddressModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CommuneModelCopyWith<$Res> get commune {
  
  return $CommuneModelCopyWith<$Res>(_self.commune, (value) {
    return _then(_self.copyWith(commune: value));
  });
}
}


/// Adds pattern-matching-related methods to [AddressModel].
extension AddressModelPatterns on AddressModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddressModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddressModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddressModel value)  $default,){
final _that = this;
switch (_that) {
case _AddressModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddressModel value)?  $default,){
final _that = this;
switch (_that) {
case _AddressModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String firstName,  String lastName,  String phone,  WilayaModel wilaya,  CommuneModel commune,  String postcode,  String street,  bool isDefault,  bool isDeliverable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddressModel() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String firstName,  String lastName,  String phone,  WilayaModel wilaya,  CommuneModel commune,  String postcode,  String street,  bool isDefault,  bool isDeliverable)  $default,) {final _that = this;
switch (_that) {
case _AddressModel():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String firstName,  String lastName,  String phone,  WilayaModel wilaya,  CommuneModel commune,  String postcode,  String street,  bool isDefault,  bool isDeliverable)?  $default,) {final _that = this;
switch (_that) {
case _AddressModel() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.phone,_that.wilaya,_that.commune,_that.postcode,_that.street,_that.isDefault,_that.isDeliverable);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _AddressModel extends AddressModel {
  const _AddressModel({required this.id, required this.firstName, required this.lastName, required this.phone, required this.wilaya, required this.commune, required this.postcode, required this.street, this.isDefault = false, this.isDeliverable = true}): super._();
  factory _AddressModel.fromJson(Map<String, dynamic> json) => _$AddressModelFromJson(json);

@override final  String id;
@override final  String firstName;
@override final  String lastName;
@override final  String phone;
@override final  WilayaModel wilaya;
@override final  CommuneModel commune;
@override final  String postcode;
@override final  String street;
@override@JsonKey() final  bool isDefault;
@override@JsonKey() final  bool isDeliverable;

/// Create a copy of AddressModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddressModelCopyWith<_AddressModel> get copyWith => __$AddressModelCopyWithImpl<_AddressModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AddressModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddressModel&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.wilaya, wilaya) || other.wilaya == wilaya)&&(identical(other.commune, commune) || other.commune == commune)&&(identical(other.postcode, postcode) || other.postcode == postcode)&&(identical(other.street, street) || other.street == street)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault)&&(identical(other.isDeliverable, isDeliverable) || other.isDeliverable == isDeliverable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,firstName,lastName,phone,wilaya,commune,postcode,street,isDefault,isDeliverable);

@override
String toString() {
  return 'AddressModel(id: $id, firstName: $firstName, lastName: $lastName, phone: $phone, wilaya: $wilaya, commune: $commune, postcode: $postcode, street: $street, isDefault: $isDefault, isDeliverable: $isDeliverable)';
}


}

/// @nodoc
abstract mixin class _$AddressModelCopyWith<$Res> implements $AddressModelCopyWith<$Res> {
  factory _$AddressModelCopyWith(_AddressModel value, $Res Function(_AddressModel) _then) = __$AddressModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String firstName, String lastName, String phone, WilayaModel wilaya, CommuneModel commune, String postcode, String street, bool isDefault, bool isDeliverable
});


@override $WilayaModelCopyWith<$Res> get wilaya;@override $CommuneModelCopyWith<$Res> get commune;

}
/// @nodoc
class __$AddressModelCopyWithImpl<$Res>
    implements _$AddressModelCopyWith<$Res> {
  __$AddressModelCopyWithImpl(this._self, this._then);

  final _AddressModel _self;
  final $Res Function(_AddressModel) _then;

/// Create a copy of AddressModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? firstName = null,Object? lastName = null,Object? phone = null,Object? wilaya = null,Object? commune = null,Object? postcode = null,Object? street = null,Object? isDefault = null,Object? isDeliverable = null,}) {
  return _then(_AddressModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,wilaya: null == wilaya ? _self.wilaya : wilaya // ignore: cast_nullable_to_non_nullable
as WilayaModel,commune: null == commune ? _self.commune : commune // ignore: cast_nullable_to_non_nullable
as CommuneModel,postcode: null == postcode ? _self.postcode : postcode // ignore: cast_nullable_to_non_nullable
as String,street: null == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,isDeliverable: null == isDeliverable ? _self.isDeliverable : isDeliverable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of AddressModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WilayaModelCopyWith<$Res> get wilaya {
  
  return $WilayaModelCopyWith<$Res>(_self.wilaya, (value) {
    return _then(_self.copyWith(wilaya: value));
  });
}/// Create a copy of AddressModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CommuneModelCopyWith<$Res> get commune {
  
  return $CommuneModelCopyWith<$Res>(_self.commune, (value) {
    return _then(_self.copyWith(commune: value));
  });
}
}


/// @nodoc
mixin _$ShippingOptionModel {

 String get mode;@JsonKey(fromJson: _money) double get fee;@JsonKey(fromJson: _money) double get baseFee; bool get isFree; String get deliveryDays;
/// Create a copy of ShippingOptionModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShippingOptionModelCopyWith<ShippingOptionModel> get copyWith => _$ShippingOptionModelCopyWithImpl<ShippingOptionModel>(this as ShippingOptionModel, _$identity);

  /// Serializes this ShippingOptionModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShippingOptionModel&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.fee, fee) || other.fee == fee)&&(identical(other.baseFee, baseFee) || other.baseFee == baseFee)&&(identical(other.isFree, isFree) || other.isFree == isFree)&&(identical(other.deliveryDays, deliveryDays) || other.deliveryDays == deliveryDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,fee,baseFee,isFree,deliveryDays);

@override
String toString() {
  return 'ShippingOptionModel(mode: $mode, fee: $fee, baseFee: $baseFee, isFree: $isFree, deliveryDays: $deliveryDays)';
}


}

/// @nodoc
abstract mixin class $ShippingOptionModelCopyWith<$Res>  {
  factory $ShippingOptionModelCopyWith(ShippingOptionModel value, $Res Function(ShippingOptionModel) _then) = _$ShippingOptionModelCopyWithImpl;
@useResult
$Res call({
 String mode,@JsonKey(fromJson: _money) double fee,@JsonKey(fromJson: _money) double baseFee, bool isFree, String deliveryDays
});




}
/// @nodoc
class _$ShippingOptionModelCopyWithImpl<$Res>
    implements $ShippingOptionModelCopyWith<$Res> {
  _$ShippingOptionModelCopyWithImpl(this._self, this._then);

  final ShippingOptionModel _self;
  final $Res Function(ShippingOptionModel) _then;

/// Create a copy of ShippingOptionModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? fee = null,Object? baseFee = null,Object? isFree = null,Object? deliveryDays = null,}) {
  return _then(_self.copyWith(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,fee: null == fee ? _self.fee : fee // ignore: cast_nullable_to_non_nullable
as double,baseFee: null == baseFee ? _self.baseFee : baseFee // ignore: cast_nullable_to_non_nullable
as double,isFree: null == isFree ? _self.isFree : isFree // ignore: cast_nullable_to_non_nullable
as bool,deliveryDays: null == deliveryDays ? _self.deliveryDays : deliveryDays // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ShippingOptionModel].
extension ShippingOptionModelPatterns on ShippingOptionModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShippingOptionModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShippingOptionModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShippingOptionModel value)  $default,){
final _that = this;
switch (_that) {
case _ShippingOptionModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShippingOptionModel value)?  $default,){
final _that = this;
switch (_that) {
case _ShippingOptionModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String mode, @JsonKey(fromJson: _money)  double fee, @JsonKey(fromJson: _money)  double baseFee,  bool isFree,  String deliveryDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShippingOptionModel() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String mode, @JsonKey(fromJson: _money)  double fee, @JsonKey(fromJson: _money)  double baseFee,  bool isFree,  String deliveryDays)  $default,) {final _that = this;
switch (_that) {
case _ShippingOptionModel():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String mode, @JsonKey(fromJson: _money)  double fee, @JsonKey(fromJson: _money)  double baseFee,  bool isFree,  String deliveryDays)?  $default,) {final _that = this;
switch (_that) {
case _ShippingOptionModel() when $default != null:
return $default(_that.mode,_that.fee,_that.baseFee,_that.isFree,_that.deliveryDays);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _ShippingOptionModel extends ShippingOptionModel {
  const _ShippingOptionModel({required this.mode, @JsonKey(fromJson: _money) required this.fee, @JsonKey(fromJson: _money) required this.baseFee, this.isFree = false, this.deliveryDays = ''}): super._();
  factory _ShippingOptionModel.fromJson(Map<String, dynamic> json) => _$ShippingOptionModelFromJson(json);

@override final  String mode;
@override@JsonKey(fromJson: _money) final  double fee;
@override@JsonKey(fromJson: _money) final  double baseFee;
@override@JsonKey() final  bool isFree;
@override@JsonKey() final  String deliveryDays;

/// Create a copy of ShippingOptionModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShippingOptionModelCopyWith<_ShippingOptionModel> get copyWith => __$ShippingOptionModelCopyWithImpl<_ShippingOptionModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShippingOptionModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShippingOptionModel&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.fee, fee) || other.fee == fee)&&(identical(other.baseFee, baseFee) || other.baseFee == baseFee)&&(identical(other.isFree, isFree) || other.isFree == isFree)&&(identical(other.deliveryDays, deliveryDays) || other.deliveryDays == deliveryDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,fee,baseFee,isFree,deliveryDays);

@override
String toString() {
  return 'ShippingOptionModel(mode: $mode, fee: $fee, baseFee: $baseFee, isFree: $isFree, deliveryDays: $deliveryDays)';
}


}

/// @nodoc
abstract mixin class _$ShippingOptionModelCopyWith<$Res> implements $ShippingOptionModelCopyWith<$Res> {
  factory _$ShippingOptionModelCopyWith(_ShippingOptionModel value, $Res Function(_ShippingOptionModel) _then) = __$ShippingOptionModelCopyWithImpl;
@override @useResult
$Res call({
 String mode,@JsonKey(fromJson: _money) double fee,@JsonKey(fromJson: _money) double baseFee, bool isFree, String deliveryDays
});




}
/// @nodoc
class __$ShippingOptionModelCopyWithImpl<$Res>
    implements _$ShippingOptionModelCopyWith<$Res> {
  __$ShippingOptionModelCopyWithImpl(this._self, this._then);

  final _ShippingOptionModel _self;
  final $Res Function(_ShippingOptionModel) _then;

/// Create a copy of ShippingOptionModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? fee = null,Object? baseFee = null,Object? isFree = null,Object? deliveryDays = null,}) {
  return _then(_ShippingOptionModel(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,fee: null == fee ? _self.fee : fee // ignore: cast_nullable_to_non_nullable
as double,baseFee: null == baseFee ? _self.baseFee : baseFee // ignore: cast_nullable_to_non_nullable
as double,isFree: null == isFree ? _self.isFree : isFree // ignore: cast_nullable_to_non_nullable
as bool,deliveryDays: null == deliveryDays ? _self.deliveryDays : deliveryDays // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ShippingQuoteModel {

 WilayaModel get wilaya; List<ShippingOptionModel> get options;@JsonKey(fromJson: _moneyOrNull) double? get freeDeliveryFrom; String get currency;
/// Create a copy of ShippingQuoteModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShippingQuoteModelCopyWith<ShippingQuoteModel> get copyWith => _$ShippingQuoteModelCopyWithImpl<ShippingQuoteModel>(this as ShippingQuoteModel, _$identity);

  /// Serializes this ShippingQuoteModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShippingQuoteModel&&(identical(other.wilaya, wilaya) || other.wilaya == wilaya)&&const DeepCollectionEquality().equals(other.options, options)&&(identical(other.freeDeliveryFrom, freeDeliveryFrom) || other.freeDeliveryFrom == freeDeliveryFrom)&&(identical(other.currency, currency) || other.currency == currency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,wilaya,const DeepCollectionEquality().hash(options),freeDeliveryFrom,currency);

@override
String toString() {
  return 'ShippingQuoteModel(wilaya: $wilaya, options: $options, freeDeliveryFrom: $freeDeliveryFrom, currency: $currency)';
}


}

/// @nodoc
abstract mixin class $ShippingQuoteModelCopyWith<$Res>  {
  factory $ShippingQuoteModelCopyWith(ShippingQuoteModel value, $Res Function(ShippingQuoteModel) _then) = _$ShippingQuoteModelCopyWithImpl;
@useResult
$Res call({
 WilayaModel wilaya, List<ShippingOptionModel> options,@JsonKey(fromJson: _moneyOrNull) double? freeDeliveryFrom, String currency
});


$WilayaModelCopyWith<$Res> get wilaya;

}
/// @nodoc
class _$ShippingQuoteModelCopyWithImpl<$Res>
    implements $ShippingQuoteModelCopyWith<$Res> {
  _$ShippingQuoteModelCopyWithImpl(this._self, this._then);

  final ShippingQuoteModel _self;
  final $Res Function(ShippingQuoteModel) _then;

/// Create a copy of ShippingQuoteModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? wilaya = null,Object? options = null,Object? freeDeliveryFrom = freezed,Object? currency = null,}) {
  return _then(_self.copyWith(
wilaya: null == wilaya ? _self.wilaya : wilaya // ignore: cast_nullable_to_non_nullable
as WilayaModel,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<ShippingOptionModel>,freeDeliveryFrom: freezed == freeDeliveryFrom ? _self.freeDeliveryFrom : freeDeliveryFrom // ignore: cast_nullable_to_non_nullable
as double?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of ShippingQuoteModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WilayaModelCopyWith<$Res> get wilaya {
  
  return $WilayaModelCopyWith<$Res>(_self.wilaya, (value) {
    return _then(_self.copyWith(wilaya: value));
  });
}
}


/// Adds pattern-matching-related methods to [ShippingQuoteModel].
extension ShippingQuoteModelPatterns on ShippingQuoteModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShippingQuoteModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShippingQuoteModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShippingQuoteModel value)  $default,){
final _that = this;
switch (_that) {
case _ShippingQuoteModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShippingQuoteModel value)?  $default,){
final _that = this;
switch (_that) {
case _ShippingQuoteModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( WilayaModel wilaya,  List<ShippingOptionModel> options, @JsonKey(fromJson: _moneyOrNull)  double? freeDeliveryFrom,  String currency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShippingQuoteModel() when $default != null:
return $default(_that.wilaya,_that.options,_that.freeDeliveryFrom,_that.currency);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( WilayaModel wilaya,  List<ShippingOptionModel> options, @JsonKey(fromJson: _moneyOrNull)  double? freeDeliveryFrom,  String currency)  $default,) {final _that = this;
switch (_that) {
case _ShippingQuoteModel():
return $default(_that.wilaya,_that.options,_that.freeDeliveryFrom,_that.currency);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( WilayaModel wilaya,  List<ShippingOptionModel> options, @JsonKey(fromJson: _moneyOrNull)  double? freeDeliveryFrom,  String currency)?  $default,) {final _that = this;
switch (_that) {
case _ShippingQuoteModel() when $default != null:
return $default(_that.wilaya,_that.options,_that.freeDeliveryFrom,_that.currency);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _ShippingQuoteModel extends ShippingQuoteModel {
  const _ShippingQuoteModel({required this.wilaya, final  List<ShippingOptionModel> options = const <ShippingOptionModel>[], @JsonKey(fromJson: _moneyOrNull) this.freeDeliveryFrom, this.currency = 'DZD'}): _options = options,super._();
  factory _ShippingQuoteModel.fromJson(Map<String, dynamic> json) => _$ShippingQuoteModelFromJson(json);

@override final  WilayaModel wilaya;
 final  List<ShippingOptionModel> _options;
@override@JsonKey() List<ShippingOptionModel> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

@override@JsonKey(fromJson: _moneyOrNull) final  double? freeDeliveryFrom;
@override@JsonKey() final  String currency;

/// Create a copy of ShippingQuoteModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShippingQuoteModelCopyWith<_ShippingQuoteModel> get copyWith => __$ShippingQuoteModelCopyWithImpl<_ShippingQuoteModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShippingQuoteModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShippingQuoteModel&&(identical(other.wilaya, wilaya) || other.wilaya == wilaya)&&const DeepCollectionEquality().equals(other._options, _options)&&(identical(other.freeDeliveryFrom, freeDeliveryFrom) || other.freeDeliveryFrom == freeDeliveryFrom)&&(identical(other.currency, currency) || other.currency == currency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,wilaya,const DeepCollectionEquality().hash(_options),freeDeliveryFrom,currency);

@override
String toString() {
  return 'ShippingQuoteModel(wilaya: $wilaya, options: $options, freeDeliveryFrom: $freeDeliveryFrom, currency: $currency)';
}


}

/// @nodoc
abstract mixin class _$ShippingQuoteModelCopyWith<$Res> implements $ShippingQuoteModelCopyWith<$Res> {
  factory _$ShippingQuoteModelCopyWith(_ShippingQuoteModel value, $Res Function(_ShippingQuoteModel) _then) = __$ShippingQuoteModelCopyWithImpl;
@override @useResult
$Res call({
 WilayaModel wilaya, List<ShippingOptionModel> options,@JsonKey(fromJson: _moneyOrNull) double? freeDeliveryFrom, String currency
});


@override $WilayaModelCopyWith<$Res> get wilaya;

}
/// @nodoc
class __$ShippingQuoteModelCopyWithImpl<$Res>
    implements _$ShippingQuoteModelCopyWith<$Res> {
  __$ShippingQuoteModelCopyWithImpl(this._self, this._then);

  final _ShippingQuoteModel _self;
  final $Res Function(_ShippingQuoteModel) _then;

/// Create a copy of ShippingQuoteModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? wilaya = null,Object? options = null,Object? freeDeliveryFrom = freezed,Object? currency = null,}) {
  return _then(_ShippingQuoteModel(
wilaya: null == wilaya ? _self.wilaya : wilaya // ignore: cast_nullable_to_non_nullable
as WilayaModel,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<ShippingOptionModel>,freeDeliveryFrom: freezed == freeDeliveryFrom ? _self.freeDeliveryFrom : freeDeliveryFrom // ignore: cast_nullable_to_non_nullable
as double?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of ShippingQuoteModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WilayaModelCopyWith<$Res> get wilaya {
  
  return $WilayaModelCopyWith<$Res>(_self.wilaya, (value) {
    return _then(_self.copyWith(wilaya: value));
  });
}
}


/// @nodoc
mixin _$ShippingInfoModel {

 ShippingOptionModel get home; ShippingOptionModel get stopdesk;@JsonKey(fromJson: _moneyOrNull) double? get freeDeliveryFrom; String get carrier;
/// Create a copy of ShippingInfoModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShippingInfoModelCopyWith<ShippingInfoModel> get copyWith => _$ShippingInfoModelCopyWithImpl<ShippingInfoModel>(this as ShippingInfoModel, _$identity);

  /// Serializes this ShippingInfoModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShippingInfoModel&&(identical(other.home, home) || other.home == home)&&(identical(other.stopdesk, stopdesk) || other.stopdesk == stopdesk)&&(identical(other.freeDeliveryFrom, freeDeliveryFrom) || other.freeDeliveryFrom == freeDeliveryFrom)&&(identical(other.carrier, carrier) || other.carrier == carrier));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,home,stopdesk,freeDeliveryFrom,carrier);

@override
String toString() {
  return 'ShippingInfoModel(home: $home, stopdesk: $stopdesk, freeDeliveryFrom: $freeDeliveryFrom, carrier: $carrier)';
}


}

/// @nodoc
abstract mixin class $ShippingInfoModelCopyWith<$Res>  {
  factory $ShippingInfoModelCopyWith(ShippingInfoModel value, $Res Function(ShippingInfoModel) _then) = _$ShippingInfoModelCopyWithImpl;
@useResult
$Res call({
 ShippingOptionModel home, ShippingOptionModel stopdesk,@JsonKey(fromJson: _moneyOrNull) double? freeDeliveryFrom, String carrier
});


$ShippingOptionModelCopyWith<$Res> get home;$ShippingOptionModelCopyWith<$Res> get stopdesk;

}
/// @nodoc
class _$ShippingInfoModelCopyWithImpl<$Res>
    implements $ShippingInfoModelCopyWith<$Res> {
  _$ShippingInfoModelCopyWithImpl(this._self, this._then);

  final ShippingInfoModel _self;
  final $Res Function(ShippingInfoModel) _then;

/// Create a copy of ShippingInfoModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? home = null,Object? stopdesk = null,Object? freeDeliveryFrom = freezed,Object? carrier = null,}) {
  return _then(_self.copyWith(
home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as ShippingOptionModel,stopdesk: null == stopdesk ? _self.stopdesk : stopdesk // ignore: cast_nullable_to_non_nullable
as ShippingOptionModel,freeDeliveryFrom: freezed == freeDeliveryFrom ? _self.freeDeliveryFrom : freeDeliveryFrom // ignore: cast_nullable_to_non_nullable
as double?,carrier: null == carrier ? _self.carrier : carrier // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of ShippingInfoModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShippingOptionModelCopyWith<$Res> get home {
  
  return $ShippingOptionModelCopyWith<$Res>(_self.home, (value) {
    return _then(_self.copyWith(home: value));
  });
}/// Create a copy of ShippingInfoModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShippingOptionModelCopyWith<$Res> get stopdesk {
  
  return $ShippingOptionModelCopyWith<$Res>(_self.stopdesk, (value) {
    return _then(_self.copyWith(stopdesk: value));
  });
}
}


/// Adds pattern-matching-related methods to [ShippingInfoModel].
extension ShippingInfoModelPatterns on ShippingInfoModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShippingInfoModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShippingInfoModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShippingInfoModel value)  $default,){
final _that = this;
switch (_that) {
case _ShippingInfoModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShippingInfoModel value)?  $default,){
final _that = this;
switch (_that) {
case _ShippingInfoModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ShippingOptionModel home,  ShippingOptionModel stopdesk, @JsonKey(fromJson: _moneyOrNull)  double? freeDeliveryFrom,  String carrier)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShippingInfoModel() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ShippingOptionModel home,  ShippingOptionModel stopdesk, @JsonKey(fromJson: _moneyOrNull)  double? freeDeliveryFrom,  String carrier)  $default,) {final _that = this;
switch (_that) {
case _ShippingInfoModel():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ShippingOptionModel home,  ShippingOptionModel stopdesk, @JsonKey(fromJson: _moneyOrNull)  double? freeDeliveryFrom,  String carrier)?  $default,) {final _that = this;
switch (_that) {
case _ShippingInfoModel() when $default != null:
return $default(_that.home,_that.stopdesk,_that.freeDeliveryFrom,_that.carrier);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _ShippingInfoModel extends ShippingInfoModel {
  const _ShippingInfoModel({required this.home, required this.stopdesk, @JsonKey(fromJson: _moneyOrNull) this.freeDeliveryFrom, this.carrier = 'Yalidine'}): super._();
  factory _ShippingInfoModel.fromJson(Map<String, dynamic> json) => _$ShippingInfoModelFromJson(json);

@override final  ShippingOptionModel home;
@override final  ShippingOptionModel stopdesk;
@override@JsonKey(fromJson: _moneyOrNull) final  double? freeDeliveryFrom;
@override@JsonKey() final  String carrier;

/// Create a copy of ShippingInfoModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShippingInfoModelCopyWith<_ShippingInfoModel> get copyWith => __$ShippingInfoModelCopyWithImpl<_ShippingInfoModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShippingInfoModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShippingInfoModel&&(identical(other.home, home) || other.home == home)&&(identical(other.stopdesk, stopdesk) || other.stopdesk == stopdesk)&&(identical(other.freeDeliveryFrom, freeDeliveryFrom) || other.freeDeliveryFrom == freeDeliveryFrom)&&(identical(other.carrier, carrier) || other.carrier == carrier));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,home,stopdesk,freeDeliveryFrom,carrier);

@override
String toString() {
  return 'ShippingInfoModel(home: $home, stopdesk: $stopdesk, freeDeliveryFrom: $freeDeliveryFrom, carrier: $carrier)';
}


}

/// @nodoc
abstract mixin class _$ShippingInfoModelCopyWith<$Res> implements $ShippingInfoModelCopyWith<$Res> {
  factory _$ShippingInfoModelCopyWith(_ShippingInfoModel value, $Res Function(_ShippingInfoModel) _then) = __$ShippingInfoModelCopyWithImpl;
@override @useResult
$Res call({
 ShippingOptionModel home, ShippingOptionModel stopdesk,@JsonKey(fromJson: _moneyOrNull) double? freeDeliveryFrom, String carrier
});


@override $ShippingOptionModelCopyWith<$Res> get home;@override $ShippingOptionModelCopyWith<$Res> get stopdesk;

}
/// @nodoc
class __$ShippingInfoModelCopyWithImpl<$Res>
    implements _$ShippingInfoModelCopyWith<$Res> {
  __$ShippingInfoModelCopyWithImpl(this._self, this._then);

  final _ShippingInfoModel _self;
  final $Res Function(_ShippingInfoModel) _then;

/// Create a copy of ShippingInfoModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? home = null,Object? stopdesk = null,Object? freeDeliveryFrom = freezed,Object? carrier = null,}) {
  return _then(_ShippingInfoModel(
home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as ShippingOptionModel,stopdesk: null == stopdesk ? _self.stopdesk : stopdesk // ignore: cast_nullable_to_non_nullable
as ShippingOptionModel,freeDeliveryFrom: freezed == freeDeliveryFrom ? _self.freeDeliveryFrom : freeDeliveryFrom // ignore: cast_nullable_to_non_nullable
as double?,carrier: null == carrier ? _self.carrier : carrier // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of ShippingInfoModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShippingOptionModelCopyWith<$Res> get home {
  
  return $ShippingOptionModelCopyWith<$Res>(_self.home, (value) {
    return _then(_self.copyWith(home: value));
  });
}/// Create a copy of ShippingInfoModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShippingOptionModelCopyWith<$Res> get stopdesk {
  
  return $ShippingOptionModelCopyWith<$Res>(_self.stopdesk, (value) {
    return _then(_self.copyWith(stopdesk: value));
  });
}
}


/// @nodoc
mixin _$StopdeskModel {

 int get id; String get name; String get address; String get commune;
/// Create a copy of StopdeskModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StopdeskModelCopyWith<StopdeskModel> get copyWith => _$StopdeskModelCopyWithImpl<StopdeskModel>(this as StopdeskModel, _$identity);

  /// Serializes this StopdeskModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StopdeskModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.commune, commune) || other.commune == commune));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,address,commune);

@override
String toString() {
  return 'StopdeskModel(id: $id, name: $name, address: $address, commune: $commune)';
}


}

/// @nodoc
abstract mixin class $StopdeskModelCopyWith<$Res>  {
  factory $StopdeskModelCopyWith(StopdeskModel value, $Res Function(StopdeskModel) _then) = _$StopdeskModelCopyWithImpl;
@useResult
$Res call({
 int id, String name, String address, String commune
});




}
/// @nodoc
class _$StopdeskModelCopyWithImpl<$Res>
    implements $StopdeskModelCopyWith<$Res> {
  _$StopdeskModelCopyWithImpl(this._self, this._then);

  final StopdeskModel _self;
  final $Res Function(StopdeskModel) _then;

/// Create a copy of StopdeskModel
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


/// Adds pattern-matching-related methods to [StopdeskModel].
extension StopdeskModelPatterns on StopdeskModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StopdeskModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StopdeskModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StopdeskModel value)  $default,){
final _that = this;
switch (_that) {
case _StopdeskModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StopdeskModel value)?  $default,){
final _that = this;
switch (_that) {
case _StopdeskModel() when $default != null:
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
case _StopdeskModel() when $default != null:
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
case _StopdeskModel():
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
case _StopdeskModel() when $default != null:
return $default(_that.id,_that.name,_that.address,_that.commune);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _StopdeskModel extends StopdeskModel {
  const _StopdeskModel({required this.id, required this.name, this.address = '', this.commune = ''}): super._();
  factory _StopdeskModel.fromJson(Map<String, dynamic> json) => _$StopdeskModelFromJson(json);

@override final  int id;
@override final  String name;
@override@JsonKey() final  String address;
@override@JsonKey() final  String commune;

/// Create a copy of StopdeskModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StopdeskModelCopyWith<_StopdeskModel> get copyWith => __$StopdeskModelCopyWithImpl<_StopdeskModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StopdeskModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StopdeskModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.commune, commune) || other.commune == commune));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,address,commune);

@override
String toString() {
  return 'StopdeskModel(id: $id, name: $name, address: $address, commune: $commune)';
}


}

/// @nodoc
abstract mixin class _$StopdeskModelCopyWith<$Res> implements $StopdeskModelCopyWith<$Res> {
  factory _$StopdeskModelCopyWith(_StopdeskModel value, $Res Function(_StopdeskModel) _then) = __$StopdeskModelCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String address, String commune
});




}
/// @nodoc
class __$StopdeskModelCopyWithImpl<$Res>
    implements _$StopdeskModelCopyWith<$Res> {
  __$StopdeskModelCopyWithImpl(this._self, this._then);

  final _StopdeskModel _self;
  final $Res Function(_StopdeskModel) _then;

/// Create a copy of StopdeskModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? address = null,Object? commune = null,}) {
  return _then(_StopdeskModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,commune: null == commune ? _self.commune : commune // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
