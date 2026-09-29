// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'checkout_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BankDetailsModel {

 String get bankName; String get ccpAccount; String get rib; String get accountHolder;
/// Create a copy of BankDetailsModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BankDetailsModelCopyWith<BankDetailsModel> get copyWith => _$BankDetailsModelCopyWithImpl<BankDetailsModel>(this as BankDetailsModel, _$identity);

  /// Serializes this BankDetailsModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BankDetailsModel&&(identical(other.bankName, bankName) || other.bankName == bankName)&&(identical(other.ccpAccount, ccpAccount) || other.ccpAccount == ccpAccount)&&(identical(other.rib, rib) || other.rib == rib)&&(identical(other.accountHolder, accountHolder) || other.accountHolder == accountHolder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bankName,ccpAccount,rib,accountHolder);

@override
String toString() {
  return 'BankDetailsModel(bankName: $bankName, ccpAccount: $ccpAccount, rib: $rib, accountHolder: $accountHolder)';
}


}

/// @nodoc
abstract mixin class $BankDetailsModelCopyWith<$Res>  {
  factory $BankDetailsModelCopyWith(BankDetailsModel value, $Res Function(BankDetailsModel) _then) = _$BankDetailsModelCopyWithImpl;
@useResult
$Res call({
 String bankName, String ccpAccount, String rib, String accountHolder
});




}
/// @nodoc
class _$BankDetailsModelCopyWithImpl<$Res>
    implements $BankDetailsModelCopyWith<$Res> {
  _$BankDetailsModelCopyWithImpl(this._self, this._then);

  final BankDetailsModel _self;
  final $Res Function(BankDetailsModel) _then;

/// Create a copy of BankDetailsModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bankName = null,Object? ccpAccount = null,Object? rib = null,Object? accountHolder = null,}) {
  return _then(_self.copyWith(
bankName: null == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String,ccpAccount: null == ccpAccount ? _self.ccpAccount : ccpAccount // ignore: cast_nullable_to_non_nullable
as String,rib: null == rib ? _self.rib : rib // ignore: cast_nullable_to_non_nullable
as String,accountHolder: null == accountHolder ? _self.accountHolder : accountHolder // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BankDetailsModel].
extension BankDetailsModelPatterns on BankDetailsModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BankDetailsModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BankDetailsModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BankDetailsModel value)  $default,){
final _that = this;
switch (_that) {
case _BankDetailsModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BankDetailsModel value)?  $default,){
final _that = this;
switch (_that) {
case _BankDetailsModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String bankName,  String ccpAccount,  String rib,  String accountHolder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BankDetailsModel() when $default != null:
return $default(_that.bankName,_that.ccpAccount,_that.rib,_that.accountHolder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String bankName,  String ccpAccount,  String rib,  String accountHolder)  $default,) {final _that = this;
switch (_that) {
case _BankDetailsModel():
return $default(_that.bankName,_that.ccpAccount,_that.rib,_that.accountHolder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String bankName,  String ccpAccount,  String rib,  String accountHolder)?  $default,) {final _that = this;
switch (_that) {
case _BankDetailsModel() when $default != null:
return $default(_that.bankName,_that.ccpAccount,_that.rib,_that.accountHolder);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _BankDetailsModel extends BankDetailsModel {
  const _BankDetailsModel({this.bankName = '', this.ccpAccount = '', this.rib = '', this.accountHolder = ''}): super._();
  factory _BankDetailsModel.fromJson(Map<String, dynamic> json) => _$BankDetailsModelFromJson(json);

@override@JsonKey() final  String bankName;
@override@JsonKey() final  String ccpAccount;
@override@JsonKey() final  String rib;
@override@JsonKey() final  String accountHolder;

/// Create a copy of BankDetailsModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BankDetailsModelCopyWith<_BankDetailsModel> get copyWith => __$BankDetailsModelCopyWithImpl<_BankDetailsModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BankDetailsModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BankDetailsModel&&(identical(other.bankName, bankName) || other.bankName == bankName)&&(identical(other.ccpAccount, ccpAccount) || other.ccpAccount == ccpAccount)&&(identical(other.rib, rib) || other.rib == rib)&&(identical(other.accountHolder, accountHolder) || other.accountHolder == accountHolder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bankName,ccpAccount,rib,accountHolder);

@override
String toString() {
  return 'BankDetailsModel(bankName: $bankName, ccpAccount: $ccpAccount, rib: $rib, accountHolder: $accountHolder)';
}


}

/// @nodoc
abstract mixin class _$BankDetailsModelCopyWith<$Res> implements $BankDetailsModelCopyWith<$Res> {
  factory _$BankDetailsModelCopyWith(_BankDetailsModel value, $Res Function(_BankDetailsModel) _then) = __$BankDetailsModelCopyWithImpl;
@override @useResult
$Res call({
 String bankName, String ccpAccount, String rib, String accountHolder
});




}
/// @nodoc
class __$BankDetailsModelCopyWithImpl<$Res>
    implements _$BankDetailsModelCopyWith<$Res> {
  __$BankDetailsModelCopyWithImpl(this._self, this._then);

  final _BankDetailsModel _self;
  final $Res Function(_BankDetailsModel) _then;

/// Create a copy of BankDetailsModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bankName = null,Object? ccpAccount = null,Object? rib = null,Object? accountHolder = null,}) {
  return _then(_BankDetailsModel(
bankName: null == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String,ccpAccount: null == ccpAccount ? _self.ccpAccount : ccpAccount // ignore: cast_nullable_to_non_nullable
as String,rib: null == rib ? _self.rib : rib // ignore: cast_nullable_to_non_nullable
as String,accountHolder: null == accountHolder ? _self.accountHolder : accountHolder // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PaymentMethodModel {

 String get code; String get label; String get description; bool get enabled;
/// Create a copy of PaymentMethodModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentMethodModelCopyWith<PaymentMethodModel> get copyWith => _$PaymentMethodModelCopyWithImpl<PaymentMethodModel>(this as PaymentMethodModel, _$identity);

  /// Serializes this PaymentMethodModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentMethodModel&&(identical(other.code, code) || other.code == code)&&(identical(other.label, label) || other.label == label)&&(identical(other.description, description) || other.description == description)&&(identical(other.enabled, enabled) || other.enabled == enabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,label,description,enabled);

@override
String toString() {
  return 'PaymentMethodModel(code: $code, label: $label, description: $description, enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class $PaymentMethodModelCopyWith<$Res>  {
  factory $PaymentMethodModelCopyWith(PaymentMethodModel value, $Res Function(PaymentMethodModel) _then) = _$PaymentMethodModelCopyWithImpl;
@useResult
$Res call({
 String code, String label, String description, bool enabled
});




}
/// @nodoc
class _$PaymentMethodModelCopyWithImpl<$Res>
    implements $PaymentMethodModelCopyWith<$Res> {
  _$PaymentMethodModelCopyWithImpl(this._self, this._then);

  final PaymentMethodModel _self;
  final $Res Function(PaymentMethodModel) _then;

/// Create a copy of PaymentMethodModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? label = null,Object? description = null,Object? enabled = null,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentMethodModel].
extension PaymentMethodModelPatterns on PaymentMethodModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentMethodModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentMethodModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentMethodModel value)  $default,){
final _that = this;
switch (_that) {
case _PaymentMethodModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentMethodModel value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentMethodModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String label,  String description,  bool enabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentMethodModel() when $default != null:
return $default(_that.code,_that.label,_that.description,_that.enabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String label,  String description,  bool enabled)  $default,) {final _that = this;
switch (_that) {
case _PaymentMethodModel():
return $default(_that.code,_that.label,_that.description,_that.enabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String label,  String description,  bool enabled)?  $default,) {final _that = this;
switch (_that) {
case _PaymentMethodModel() when $default != null:
return $default(_that.code,_that.label,_that.description,_that.enabled);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _PaymentMethodModel extends PaymentMethodModel {
  const _PaymentMethodModel({required this.code, required this.label, this.description = '', this.enabled = true}): super._();
  factory _PaymentMethodModel.fromJson(Map<String, dynamic> json) => _$PaymentMethodModelFromJson(json);

@override final  String code;
@override final  String label;
@override@JsonKey() final  String description;
@override@JsonKey() final  bool enabled;

/// Create a copy of PaymentMethodModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentMethodModelCopyWith<_PaymentMethodModel> get copyWith => __$PaymentMethodModelCopyWithImpl<_PaymentMethodModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaymentMethodModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentMethodModel&&(identical(other.code, code) || other.code == code)&&(identical(other.label, label) || other.label == label)&&(identical(other.description, description) || other.description == description)&&(identical(other.enabled, enabled) || other.enabled == enabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,label,description,enabled);

@override
String toString() {
  return 'PaymentMethodModel(code: $code, label: $label, description: $description, enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class _$PaymentMethodModelCopyWith<$Res> implements $PaymentMethodModelCopyWith<$Res> {
  factory _$PaymentMethodModelCopyWith(_PaymentMethodModel value, $Res Function(_PaymentMethodModel) _then) = __$PaymentMethodModelCopyWithImpl;
@override @useResult
$Res call({
 String code, String label, String description, bool enabled
});




}
/// @nodoc
class __$PaymentMethodModelCopyWithImpl<$Res>
    implements _$PaymentMethodModelCopyWith<$Res> {
  __$PaymentMethodModelCopyWithImpl(this._self, this._then);

  final _PaymentMethodModel _self;
  final $Res Function(_PaymentMethodModel) _then;

/// Create a copy of PaymentMethodModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? label = null,Object? description = null,Object? enabled = null,}) {
  return _then(_PaymentMethodModel(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$PaymentOptionsModel {

 List<PaymentMethodModel> get methods; BankDetailsModel get bankDetails; int get receiptValidationHours;
/// Create a copy of PaymentOptionsModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentOptionsModelCopyWith<PaymentOptionsModel> get copyWith => _$PaymentOptionsModelCopyWithImpl<PaymentOptionsModel>(this as PaymentOptionsModel, _$identity);

  /// Serializes this PaymentOptionsModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentOptionsModel&&const DeepCollectionEquality().equals(other.methods, methods)&&(identical(other.bankDetails, bankDetails) || other.bankDetails == bankDetails)&&(identical(other.receiptValidationHours, receiptValidationHours) || other.receiptValidationHours == receiptValidationHours));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(methods),bankDetails,receiptValidationHours);

@override
String toString() {
  return 'PaymentOptionsModel(methods: $methods, bankDetails: $bankDetails, receiptValidationHours: $receiptValidationHours)';
}


}

/// @nodoc
abstract mixin class $PaymentOptionsModelCopyWith<$Res>  {
  factory $PaymentOptionsModelCopyWith(PaymentOptionsModel value, $Res Function(PaymentOptionsModel) _then) = _$PaymentOptionsModelCopyWithImpl;
@useResult
$Res call({
 List<PaymentMethodModel> methods, BankDetailsModel bankDetails, int receiptValidationHours
});


$BankDetailsModelCopyWith<$Res> get bankDetails;

}
/// @nodoc
class _$PaymentOptionsModelCopyWithImpl<$Res>
    implements $PaymentOptionsModelCopyWith<$Res> {
  _$PaymentOptionsModelCopyWithImpl(this._self, this._then);

  final PaymentOptionsModel _self;
  final $Res Function(PaymentOptionsModel) _then;

/// Create a copy of PaymentOptionsModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? methods = null,Object? bankDetails = null,Object? receiptValidationHours = null,}) {
  return _then(_self.copyWith(
methods: null == methods ? _self.methods : methods // ignore: cast_nullable_to_non_nullable
as List<PaymentMethodModel>,bankDetails: null == bankDetails ? _self.bankDetails : bankDetails // ignore: cast_nullable_to_non_nullable
as BankDetailsModel,receiptValidationHours: null == receiptValidationHours ? _self.receiptValidationHours : receiptValidationHours // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of PaymentOptionsModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BankDetailsModelCopyWith<$Res> get bankDetails {
  
  return $BankDetailsModelCopyWith<$Res>(_self.bankDetails, (value) {
    return _then(_self.copyWith(bankDetails: value));
  });
}
}


/// Adds pattern-matching-related methods to [PaymentOptionsModel].
extension PaymentOptionsModelPatterns on PaymentOptionsModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentOptionsModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentOptionsModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentOptionsModel value)  $default,){
final _that = this;
switch (_that) {
case _PaymentOptionsModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentOptionsModel value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentOptionsModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PaymentMethodModel> methods,  BankDetailsModel bankDetails,  int receiptValidationHours)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentOptionsModel() when $default != null:
return $default(_that.methods,_that.bankDetails,_that.receiptValidationHours);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PaymentMethodModel> methods,  BankDetailsModel bankDetails,  int receiptValidationHours)  $default,) {final _that = this;
switch (_that) {
case _PaymentOptionsModel():
return $default(_that.methods,_that.bankDetails,_that.receiptValidationHours);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PaymentMethodModel> methods,  BankDetailsModel bankDetails,  int receiptValidationHours)?  $default,) {final _that = this;
switch (_that) {
case _PaymentOptionsModel() when $default != null:
return $default(_that.methods,_that.bankDetails,_that.receiptValidationHours);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _PaymentOptionsModel extends PaymentOptionsModel {
  const _PaymentOptionsModel({final  List<PaymentMethodModel> methods = const [], this.bankDetails = const BankDetailsModel(), this.receiptValidationHours = 24}): _methods = methods,super._();
  factory _PaymentOptionsModel.fromJson(Map<String, dynamic> json) => _$PaymentOptionsModelFromJson(json);

 final  List<PaymentMethodModel> _methods;
@override@JsonKey() List<PaymentMethodModel> get methods {
  if (_methods is EqualUnmodifiableListView) return _methods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_methods);
}

@override@JsonKey() final  BankDetailsModel bankDetails;
@override@JsonKey() final  int receiptValidationHours;

/// Create a copy of PaymentOptionsModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentOptionsModelCopyWith<_PaymentOptionsModel> get copyWith => __$PaymentOptionsModelCopyWithImpl<_PaymentOptionsModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaymentOptionsModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentOptionsModel&&const DeepCollectionEquality().equals(other._methods, _methods)&&(identical(other.bankDetails, bankDetails) || other.bankDetails == bankDetails)&&(identical(other.receiptValidationHours, receiptValidationHours) || other.receiptValidationHours == receiptValidationHours));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_methods),bankDetails,receiptValidationHours);

@override
String toString() {
  return 'PaymentOptionsModel(methods: $methods, bankDetails: $bankDetails, receiptValidationHours: $receiptValidationHours)';
}


}

/// @nodoc
abstract mixin class _$PaymentOptionsModelCopyWith<$Res> implements $PaymentOptionsModelCopyWith<$Res> {
  factory _$PaymentOptionsModelCopyWith(_PaymentOptionsModel value, $Res Function(_PaymentOptionsModel) _then) = __$PaymentOptionsModelCopyWithImpl;
@override @useResult
$Res call({
 List<PaymentMethodModel> methods, BankDetailsModel bankDetails, int receiptValidationHours
});


@override $BankDetailsModelCopyWith<$Res> get bankDetails;

}
/// @nodoc
class __$PaymentOptionsModelCopyWithImpl<$Res>
    implements _$PaymentOptionsModelCopyWith<$Res> {
  __$PaymentOptionsModelCopyWithImpl(this._self, this._then);

  final _PaymentOptionsModel _self;
  final $Res Function(_PaymentOptionsModel) _then;

/// Create a copy of PaymentOptionsModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? methods = null,Object? bankDetails = null,Object? receiptValidationHours = null,}) {
  return _then(_PaymentOptionsModel(
methods: null == methods ? _self._methods : methods // ignore: cast_nullable_to_non_nullable
as List<PaymentMethodModel>,bankDetails: null == bankDetails ? _self.bankDetails : bankDetails // ignore: cast_nullable_to_non_nullable
as BankDetailsModel,receiptValidationHours: null == receiptValidationHours ? _self.receiptValidationHours : receiptValidationHours // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of PaymentOptionsModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BankDetailsModelCopyWith<$Res> get bankDetails {
  
  return $BankDetailsModelCopyWith<$Res>(_self.bankDetails, (value) {
    return _then(_self.copyWith(bankDetails: value));
  });
}
}


/// @nodoc
mixin _$CheckoutLineModel {

 Map<String, dynamic> get product; String? get size; String? get color; int get quantity;@JsonKey(fromJson: _money) double get unitPrice;@JsonKey(fromJson: _money) double get lineTotal;
/// Create a copy of CheckoutLineModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckoutLineModelCopyWith<CheckoutLineModel> get copyWith => _$CheckoutLineModelCopyWithImpl<CheckoutLineModel>(this as CheckoutLineModel, _$identity);

  /// Serializes this CheckoutLineModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutLineModel&&const DeepCollectionEquality().equals(other.product, product)&&(identical(other.size, size) || other.size == size)&&(identical(other.color, color) || other.color == color)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(product),size,color,quantity,unitPrice,lineTotal);

@override
String toString() {
  return 'CheckoutLineModel(product: $product, size: $size, color: $color, quantity: $quantity, unitPrice: $unitPrice, lineTotal: $lineTotal)';
}


}

/// @nodoc
abstract mixin class $CheckoutLineModelCopyWith<$Res>  {
  factory $CheckoutLineModelCopyWith(CheckoutLineModel value, $Res Function(CheckoutLineModel) _then) = _$CheckoutLineModelCopyWithImpl;
@useResult
$Res call({
 Map<String, dynamic> product, String? size, String? color, int quantity,@JsonKey(fromJson: _money) double unitPrice,@JsonKey(fromJson: _money) double lineTotal
});




}
/// @nodoc
class _$CheckoutLineModelCopyWithImpl<$Res>
    implements $CheckoutLineModelCopyWith<$Res> {
  _$CheckoutLineModelCopyWithImpl(this._self, this._then);

  final CheckoutLineModel _self;
  final $Res Function(CheckoutLineModel) _then;

/// Create a copy of CheckoutLineModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? product = null,Object? size = freezed,Object? color = freezed,Object? quantity = null,Object? unitPrice = null,Object? lineTotal = null,}) {
  return _then(_self.copyWith(
product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckoutLineModel].
extension CheckoutLineModelPatterns on CheckoutLineModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckoutLineModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckoutLineModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckoutLineModel value)  $default,){
final _that = this;
switch (_that) {
case _CheckoutLineModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckoutLineModel value)?  $default,){
final _that = this;
switch (_that) {
case _CheckoutLineModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, dynamic> product,  String? size,  String? color,  int quantity, @JsonKey(fromJson: _money)  double unitPrice, @JsonKey(fromJson: _money)  double lineTotal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckoutLineModel() when $default != null:
return $default(_that.product,_that.size,_that.color,_that.quantity,_that.unitPrice,_that.lineTotal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, dynamic> product,  String? size,  String? color,  int quantity, @JsonKey(fromJson: _money)  double unitPrice, @JsonKey(fromJson: _money)  double lineTotal)  $default,) {final _that = this;
switch (_that) {
case _CheckoutLineModel():
return $default(_that.product,_that.size,_that.color,_that.quantity,_that.unitPrice,_that.lineTotal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, dynamic> product,  String? size,  String? color,  int quantity, @JsonKey(fromJson: _money)  double unitPrice, @JsonKey(fromJson: _money)  double lineTotal)?  $default,) {final _that = this;
switch (_that) {
case _CheckoutLineModel() when $default != null:
return $default(_that.product,_that.size,_that.color,_that.quantity,_that.unitPrice,_that.lineTotal);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _CheckoutLineModel extends CheckoutLineModel {
  const _CheckoutLineModel({required final  Map<String, dynamic> product, this.size, this.color, required this.quantity, @JsonKey(fromJson: _money) required this.unitPrice, @JsonKey(fromJson: _money) required this.lineTotal}): _product = product,super._();
  factory _CheckoutLineModel.fromJson(Map<String, dynamic> json) => _$CheckoutLineModelFromJson(json);

 final  Map<String, dynamic> _product;
@override Map<String, dynamic> get product {
  if (_product is EqualUnmodifiableMapView) return _product;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_product);
}

@override final  String? size;
@override final  String? color;
@override final  int quantity;
@override@JsonKey(fromJson: _money) final  double unitPrice;
@override@JsonKey(fromJson: _money) final  double lineTotal;

/// Create a copy of CheckoutLineModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckoutLineModelCopyWith<_CheckoutLineModel> get copyWith => __$CheckoutLineModelCopyWithImpl<_CheckoutLineModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CheckoutLineModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckoutLineModel&&const DeepCollectionEquality().equals(other._product, _product)&&(identical(other.size, size) || other.size == size)&&(identical(other.color, color) || other.color == color)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_product),size,color,quantity,unitPrice,lineTotal);

@override
String toString() {
  return 'CheckoutLineModel(product: $product, size: $size, color: $color, quantity: $quantity, unitPrice: $unitPrice, lineTotal: $lineTotal)';
}


}

/// @nodoc
abstract mixin class _$CheckoutLineModelCopyWith<$Res> implements $CheckoutLineModelCopyWith<$Res> {
  factory _$CheckoutLineModelCopyWith(_CheckoutLineModel value, $Res Function(_CheckoutLineModel) _then) = __$CheckoutLineModelCopyWithImpl;
@override @useResult
$Res call({
 Map<String, dynamic> product, String? size, String? color, int quantity,@JsonKey(fromJson: _money) double unitPrice,@JsonKey(fromJson: _money) double lineTotal
});




}
/// @nodoc
class __$CheckoutLineModelCopyWithImpl<$Res>
    implements _$CheckoutLineModelCopyWith<$Res> {
  __$CheckoutLineModelCopyWithImpl(this._self, this._then);

  final _CheckoutLineModel _self;
  final $Res Function(_CheckoutLineModel) _then;

/// Create a copy of CheckoutLineModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? product = null,Object? size = freezed,Object? color = freezed,Object? quantity = null,Object? unitPrice = null,Object? lineTotal = null,}) {
  return _then(_CheckoutLineModel(
product: null == product ? _self._product : product // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$CheckoutSummaryModel {

 int get itemCount;@JsonKey(fromJson: _money) double get subtotal;@JsonKey(fromJson: _money) double get shippingFee;@JsonKey(fromJson: _money) double get tax;@JsonKey(fromJson: _money) double get discount; String get discountLabel; String get couponCode; Map<String, dynamic>? get coupon;@JsonKey(fromJson: _money) double get total; String get currency;
/// Create a copy of CheckoutSummaryModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckoutSummaryModelCopyWith<CheckoutSummaryModel> get copyWith => _$CheckoutSummaryModelCopyWithImpl<CheckoutSummaryModel>(this as CheckoutSummaryModel, _$identity);

  /// Serializes this CheckoutSummaryModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutSummaryModel&&(identical(other.itemCount, itemCount) || other.itemCount == itemCount)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.shippingFee, shippingFee) || other.shippingFee == shippingFee)&&(identical(other.tax, tax) || other.tax == tax)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.discountLabel, discountLabel) || other.discountLabel == discountLabel)&&(identical(other.couponCode, couponCode) || other.couponCode == couponCode)&&const DeepCollectionEquality().equals(other.coupon, coupon)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,itemCount,subtotal,shippingFee,tax,discount,discountLabel,couponCode,const DeepCollectionEquality().hash(coupon),total,currency);

@override
String toString() {
  return 'CheckoutSummaryModel(itemCount: $itemCount, subtotal: $subtotal, shippingFee: $shippingFee, tax: $tax, discount: $discount, discountLabel: $discountLabel, couponCode: $couponCode, coupon: $coupon, total: $total, currency: $currency)';
}


}

/// @nodoc
abstract mixin class $CheckoutSummaryModelCopyWith<$Res>  {
  factory $CheckoutSummaryModelCopyWith(CheckoutSummaryModel value, $Res Function(CheckoutSummaryModel) _then) = _$CheckoutSummaryModelCopyWithImpl;
@useResult
$Res call({
 int itemCount,@JsonKey(fromJson: _money) double subtotal,@JsonKey(fromJson: _money) double shippingFee,@JsonKey(fromJson: _money) double tax,@JsonKey(fromJson: _money) double discount, String discountLabel, String couponCode, Map<String, dynamic>? coupon,@JsonKey(fromJson: _money) double total, String currency
});




}
/// @nodoc
class _$CheckoutSummaryModelCopyWithImpl<$Res>
    implements $CheckoutSummaryModelCopyWith<$Res> {
  _$CheckoutSummaryModelCopyWithImpl(this._self, this._then);

  final CheckoutSummaryModel _self;
  final $Res Function(CheckoutSummaryModel) _then;

/// Create a copy of CheckoutSummaryModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itemCount = null,Object? subtotal = null,Object? shippingFee = null,Object? tax = null,Object? discount = null,Object? discountLabel = null,Object? couponCode = null,Object? coupon = freezed,Object? total = null,Object? currency = null,}) {
  return _then(_self.copyWith(
itemCount: null == itemCount ? _self.itemCount : itemCount // ignore: cast_nullable_to_non_nullable
as int,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as double,shippingFee: null == shippingFee ? _self.shippingFee : shippingFee // ignore: cast_nullable_to_non_nullable
as double,tax: null == tax ? _self.tax : tax // ignore: cast_nullable_to_non_nullable
as double,discount: null == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as double,discountLabel: null == discountLabel ? _self.discountLabel : discountLabel // ignore: cast_nullable_to_non_nullable
as String,couponCode: null == couponCode ? _self.couponCode : couponCode // ignore: cast_nullable_to_non_nullable
as String,coupon: freezed == coupon ? _self.coupon : coupon // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckoutSummaryModel].
extension CheckoutSummaryModelPatterns on CheckoutSummaryModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckoutSummaryModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckoutSummaryModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckoutSummaryModel value)  $default,){
final _that = this;
switch (_that) {
case _CheckoutSummaryModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckoutSummaryModel value)?  $default,){
final _that = this;
switch (_that) {
case _CheckoutSummaryModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int itemCount, @JsonKey(fromJson: _money)  double subtotal, @JsonKey(fromJson: _money)  double shippingFee, @JsonKey(fromJson: _money)  double tax, @JsonKey(fromJson: _money)  double discount,  String discountLabel,  String couponCode,  Map<String, dynamic>? coupon, @JsonKey(fromJson: _money)  double total,  String currency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckoutSummaryModel() when $default != null:
return $default(_that.itemCount,_that.subtotal,_that.shippingFee,_that.tax,_that.discount,_that.discountLabel,_that.couponCode,_that.coupon,_that.total,_that.currency);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int itemCount, @JsonKey(fromJson: _money)  double subtotal, @JsonKey(fromJson: _money)  double shippingFee, @JsonKey(fromJson: _money)  double tax, @JsonKey(fromJson: _money)  double discount,  String discountLabel,  String couponCode,  Map<String, dynamic>? coupon, @JsonKey(fromJson: _money)  double total,  String currency)  $default,) {final _that = this;
switch (_that) {
case _CheckoutSummaryModel():
return $default(_that.itemCount,_that.subtotal,_that.shippingFee,_that.tax,_that.discount,_that.discountLabel,_that.couponCode,_that.coupon,_that.total,_that.currency);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int itemCount, @JsonKey(fromJson: _money)  double subtotal, @JsonKey(fromJson: _money)  double shippingFee, @JsonKey(fromJson: _money)  double tax, @JsonKey(fromJson: _money)  double discount,  String discountLabel,  String couponCode,  Map<String, dynamic>? coupon, @JsonKey(fromJson: _money)  double total,  String currency)?  $default,) {final _that = this;
switch (_that) {
case _CheckoutSummaryModel() when $default != null:
return $default(_that.itemCount,_that.subtotal,_that.shippingFee,_that.tax,_that.discount,_that.discountLabel,_that.couponCode,_that.coupon,_that.total,_that.currency);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _CheckoutSummaryModel extends CheckoutSummaryModel {
  const _CheckoutSummaryModel({required this.itemCount, @JsonKey(fromJson: _money) required this.subtotal, @JsonKey(fromJson: _money) required this.shippingFee, @JsonKey(fromJson: _money) this.tax = 0, @JsonKey(fromJson: _money) this.discount = 0, this.discountLabel = '', this.couponCode = '', final  Map<String, dynamic>? coupon, @JsonKey(fromJson: _money) required this.total, this.currency = 'DZD'}): _coupon = coupon,super._();
  factory _CheckoutSummaryModel.fromJson(Map<String, dynamic> json) => _$CheckoutSummaryModelFromJson(json);

@override final  int itemCount;
@override@JsonKey(fromJson: _money) final  double subtotal;
@override@JsonKey(fromJson: _money) final  double shippingFee;
@override@JsonKey(fromJson: _money) final  double tax;
@override@JsonKey(fromJson: _money) final  double discount;
@override@JsonKey() final  String discountLabel;
@override@JsonKey() final  String couponCode;
 final  Map<String, dynamic>? _coupon;
@override Map<String, dynamic>? get coupon {
  final value = _coupon;
  if (value == null) return null;
  if (_coupon is EqualUnmodifiableMapView) return _coupon;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override@JsonKey(fromJson: _money) final  double total;
@override@JsonKey() final  String currency;

/// Create a copy of CheckoutSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckoutSummaryModelCopyWith<_CheckoutSummaryModel> get copyWith => __$CheckoutSummaryModelCopyWithImpl<_CheckoutSummaryModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CheckoutSummaryModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckoutSummaryModel&&(identical(other.itemCount, itemCount) || other.itemCount == itemCount)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.shippingFee, shippingFee) || other.shippingFee == shippingFee)&&(identical(other.tax, tax) || other.tax == tax)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.discountLabel, discountLabel) || other.discountLabel == discountLabel)&&(identical(other.couponCode, couponCode) || other.couponCode == couponCode)&&const DeepCollectionEquality().equals(other._coupon, _coupon)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,itemCount,subtotal,shippingFee,tax,discount,discountLabel,couponCode,const DeepCollectionEquality().hash(_coupon),total,currency);

@override
String toString() {
  return 'CheckoutSummaryModel(itemCount: $itemCount, subtotal: $subtotal, shippingFee: $shippingFee, tax: $tax, discount: $discount, discountLabel: $discountLabel, couponCode: $couponCode, coupon: $coupon, total: $total, currency: $currency)';
}


}

/// @nodoc
abstract mixin class _$CheckoutSummaryModelCopyWith<$Res> implements $CheckoutSummaryModelCopyWith<$Res> {
  factory _$CheckoutSummaryModelCopyWith(_CheckoutSummaryModel value, $Res Function(_CheckoutSummaryModel) _then) = __$CheckoutSummaryModelCopyWithImpl;
@override @useResult
$Res call({
 int itemCount,@JsonKey(fromJson: _money) double subtotal,@JsonKey(fromJson: _money) double shippingFee,@JsonKey(fromJson: _money) double tax,@JsonKey(fromJson: _money) double discount, String discountLabel, String couponCode, Map<String, dynamic>? coupon,@JsonKey(fromJson: _money) double total, String currency
});




}
/// @nodoc
class __$CheckoutSummaryModelCopyWithImpl<$Res>
    implements _$CheckoutSummaryModelCopyWith<$Res> {
  __$CheckoutSummaryModelCopyWithImpl(this._self, this._then);

  final _CheckoutSummaryModel _self;
  final $Res Function(_CheckoutSummaryModel) _then;

/// Create a copy of CheckoutSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itemCount = null,Object? subtotal = null,Object? shippingFee = null,Object? tax = null,Object? discount = null,Object? discountLabel = null,Object? couponCode = null,Object? coupon = freezed,Object? total = null,Object? currency = null,}) {
  return _then(_CheckoutSummaryModel(
itemCount: null == itemCount ? _self.itemCount : itemCount // ignore: cast_nullable_to_non_nullable
as int,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as double,shippingFee: null == shippingFee ? _self.shippingFee : shippingFee // ignore: cast_nullable_to_non_nullable
as double,tax: null == tax ? _self.tax : tax // ignore: cast_nullable_to_non_nullable
as double,discount: null == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as double,discountLabel: null == discountLabel ? _self.discountLabel : discountLabel // ignore: cast_nullable_to_non_nullable
as String,couponCode: null == couponCode ? _self.couponCode : couponCode // ignore: cast_nullable_to_non_nullable
as String,coupon: freezed == coupon ? _self._coupon : coupon // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CheckoutPreviewModel {

 List<CheckoutLineModel> get items; Map<String, dynamic> get address; Map<String, dynamic> get delivery; String? get paymentMethod; CheckoutSummaryModel get summary; PaymentOptionsModel get payment;
/// Create a copy of CheckoutPreviewModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckoutPreviewModelCopyWith<CheckoutPreviewModel> get copyWith => _$CheckoutPreviewModelCopyWithImpl<CheckoutPreviewModel>(this as CheckoutPreviewModel, _$identity);

  /// Serializes this CheckoutPreviewModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutPreviewModel&&const DeepCollectionEquality().equals(other.items, items)&&const DeepCollectionEquality().equals(other.address, address)&&const DeepCollectionEquality().equals(other.delivery, delivery)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.payment, payment) || other.payment == payment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),const DeepCollectionEquality().hash(address),const DeepCollectionEquality().hash(delivery),paymentMethod,summary,payment);

@override
String toString() {
  return 'CheckoutPreviewModel(items: $items, address: $address, delivery: $delivery, paymentMethod: $paymentMethod, summary: $summary, payment: $payment)';
}


}

/// @nodoc
abstract mixin class $CheckoutPreviewModelCopyWith<$Res>  {
  factory $CheckoutPreviewModelCopyWith(CheckoutPreviewModel value, $Res Function(CheckoutPreviewModel) _then) = _$CheckoutPreviewModelCopyWithImpl;
@useResult
$Res call({
 List<CheckoutLineModel> items, Map<String, dynamic> address, Map<String, dynamic> delivery, String? paymentMethod, CheckoutSummaryModel summary, PaymentOptionsModel payment
});


$CheckoutSummaryModelCopyWith<$Res> get summary;$PaymentOptionsModelCopyWith<$Res> get payment;

}
/// @nodoc
class _$CheckoutPreviewModelCopyWithImpl<$Res>
    implements $CheckoutPreviewModelCopyWith<$Res> {
  _$CheckoutPreviewModelCopyWithImpl(this._self, this._then);

  final CheckoutPreviewModel _self;
  final $Res Function(CheckoutPreviewModel) _then;

/// Create a copy of CheckoutPreviewModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? address = null,Object? delivery = null,Object? paymentMethod = freezed,Object? summary = null,Object? payment = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CheckoutLineModel>,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,delivery: null == delivery ? _self.delivery : delivery // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as String?,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as CheckoutSummaryModel,payment: null == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as PaymentOptionsModel,
  ));
}
/// Create a copy of CheckoutPreviewModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CheckoutSummaryModelCopyWith<$Res> get summary {
  
  return $CheckoutSummaryModelCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of CheckoutPreviewModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentOptionsModelCopyWith<$Res> get payment {
  
  return $PaymentOptionsModelCopyWith<$Res>(_self.payment, (value) {
    return _then(_self.copyWith(payment: value));
  });
}
}


/// Adds pattern-matching-related methods to [CheckoutPreviewModel].
extension CheckoutPreviewModelPatterns on CheckoutPreviewModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckoutPreviewModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckoutPreviewModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckoutPreviewModel value)  $default,){
final _that = this;
switch (_that) {
case _CheckoutPreviewModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckoutPreviewModel value)?  $default,){
final _that = this;
switch (_that) {
case _CheckoutPreviewModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CheckoutLineModel> items,  Map<String, dynamic> address,  Map<String, dynamic> delivery,  String? paymentMethod,  CheckoutSummaryModel summary,  PaymentOptionsModel payment)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckoutPreviewModel() when $default != null:
return $default(_that.items,_that.address,_that.delivery,_that.paymentMethod,_that.summary,_that.payment);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CheckoutLineModel> items,  Map<String, dynamic> address,  Map<String, dynamic> delivery,  String? paymentMethod,  CheckoutSummaryModel summary,  PaymentOptionsModel payment)  $default,) {final _that = this;
switch (_that) {
case _CheckoutPreviewModel():
return $default(_that.items,_that.address,_that.delivery,_that.paymentMethod,_that.summary,_that.payment);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CheckoutLineModel> items,  Map<String, dynamic> address,  Map<String, dynamic> delivery,  String? paymentMethod,  CheckoutSummaryModel summary,  PaymentOptionsModel payment)?  $default,) {final _that = this;
switch (_that) {
case _CheckoutPreviewModel() when $default != null:
return $default(_that.items,_that.address,_that.delivery,_that.paymentMethod,_that.summary,_that.payment);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _CheckoutPreviewModel extends CheckoutPreviewModel {
  const _CheckoutPreviewModel({required final  List<CheckoutLineModel> items, required final  Map<String, dynamic> address, required final  Map<String, dynamic> delivery, this.paymentMethod, required this.summary, required this.payment}): _items = items,_address = address,_delivery = delivery,super._();
  factory _CheckoutPreviewModel.fromJson(Map<String, dynamic> json) => _$CheckoutPreviewModelFromJson(json);

 final  List<CheckoutLineModel> _items;
@override List<CheckoutLineModel> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  Map<String, dynamic> _address;
@override Map<String, dynamic> get address {
  if (_address is EqualUnmodifiableMapView) return _address;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_address);
}

 final  Map<String, dynamic> _delivery;
@override Map<String, dynamic> get delivery {
  if (_delivery is EqualUnmodifiableMapView) return _delivery;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_delivery);
}

@override final  String? paymentMethod;
@override final  CheckoutSummaryModel summary;
@override final  PaymentOptionsModel payment;

/// Create a copy of CheckoutPreviewModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckoutPreviewModelCopyWith<_CheckoutPreviewModel> get copyWith => __$CheckoutPreviewModelCopyWithImpl<_CheckoutPreviewModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CheckoutPreviewModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckoutPreviewModel&&const DeepCollectionEquality().equals(other._items, _items)&&const DeepCollectionEquality().equals(other._address, _address)&&const DeepCollectionEquality().equals(other._delivery, _delivery)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.payment, payment) || other.payment == payment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_address),const DeepCollectionEquality().hash(_delivery),paymentMethod,summary,payment);

@override
String toString() {
  return 'CheckoutPreviewModel(items: $items, address: $address, delivery: $delivery, paymentMethod: $paymentMethod, summary: $summary, payment: $payment)';
}


}

/// @nodoc
abstract mixin class _$CheckoutPreviewModelCopyWith<$Res> implements $CheckoutPreviewModelCopyWith<$Res> {
  factory _$CheckoutPreviewModelCopyWith(_CheckoutPreviewModel value, $Res Function(_CheckoutPreviewModel) _then) = __$CheckoutPreviewModelCopyWithImpl;
@override @useResult
$Res call({
 List<CheckoutLineModel> items, Map<String, dynamic> address, Map<String, dynamic> delivery, String? paymentMethod, CheckoutSummaryModel summary, PaymentOptionsModel payment
});


@override $CheckoutSummaryModelCopyWith<$Res> get summary;@override $PaymentOptionsModelCopyWith<$Res> get payment;

}
/// @nodoc
class __$CheckoutPreviewModelCopyWithImpl<$Res>
    implements _$CheckoutPreviewModelCopyWith<$Res> {
  __$CheckoutPreviewModelCopyWithImpl(this._self, this._then);

  final _CheckoutPreviewModel _self;
  final $Res Function(_CheckoutPreviewModel) _then;

/// Create a copy of CheckoutPreviewModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? address = null,Object? delivery = null,Object? paymentMethod = freezed,Object? summary = null,Object? payment = null,}) {
  return _then(_CheckoutPreviewModel(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CheckoutLineModel>,address: null == address ? _self._address : address // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,delivery: null == delivery ? _self._delivery : delivery // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as String?,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as CheckoutSummaryModel,payment: null == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as PaymentOptionsModel,
  ));
}

/// Create a copy of CheckoutPreviewModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CheckoutSummaryModelCopyWith<$Res> get summary {
  
  return $CheckoutSummaryModelCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of CheckoutPreviewModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentOptionsModelCopyWith<$Res> get payment {
  
  return $PaymentOptionsModelCopyWith<$Res>(_self.payment, (value) {
    return _then(_self.copyWith(payment: value));
  });
}
}


/// @nodoc
mixin _$OrderReceiptModel {

 String get status; String get contentType; DateTime? get submittedAt; String get rejectionReason;
/// Create a copy of OrderReceiptModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderReceiptModelCopyWith<OrderReceiptModel> get copyWith => _$OrderReceiptModelCopyWithImpl<OrderReceiptModel>(this as OrderReceiptModel, _$identity);

  /// Serializes this OrderReceiptModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderReceiptModel&&(identical(other.status, status) || other.status == status)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,contentType,submittedAt,rejectionReason);

@override
String toString() {
  return 'OrderReceiptModel(status: $status, contentType: $contentType, submittedAt: $submittedAt, rejectionReason: $rejectionReason)';
}


}

/// @nodoc
abstract mixin class $OrderReceiptModelCopyWith<$Res>  {
  factory $OrderReceiptModelCopyWith(OrderReceiptModel value, $Res Function(OrderReceiptModel) _then) = _$OrderReceiptModelCopyWithImpl;
@useResult
$Res call({
 String status, String contentType, DateTime? submittedAt, String rejectionReason
});




}
/// @nodoc
class _$OrderReceiptModelCopyWithImpl<$Res>
    implements $OrderReceiptModelCopyWith<$Res> {
  _$OrderReceiptModelCopyWithImpl(this._self, this._then);

  final OrderReceiptModel _self;
  final $Res Function(OrderReceiptModel) _then;

/// Create a copy of OrderReceiptModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? contentType = null,Object? submittedAt = freezed,Object? rejectionReason = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectionReason: null == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderReceiptModel].
extension OrderReceiptModelPatterns on OrderReceiptModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderReceiptModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderReceiptModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderReceiptModel value)  $default,){
final _that = this;
switch (_that) {
case _OrderReceiptModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderReceiptModel value)?  $default,){
final _that = this;
switch (_that) {
case _OrderReceiptModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  String contentType,  DateTime? submittedAt,  String rejectionReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderReceiptModel() when $default != null:
return $default(_that.status,_that.contentType,_that.submittedAt,_that.rejectionReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  String contentType,  DateTime? submittedAt,  String rejectionReason)  $default,) {final _that = this;
switch (_that) {
case _OrderReceiptModel():
return $default(_that.status,_that.contentType,_that.submittedAt,_that.rejectionReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  String contentType,  DateTime? submittedAt,  String rejectionReason)?  $default,) {final _that = this;
switch (_that) {
case _OrderReceiptModel() when $default != null:
return $default(_that.status,_that.contentType,_that.submittedAt,_that.rejectionReason);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _OrderReceiptModel extends OrderReceiptModel {
  const _OrderReceiptModel({required this.status, this.contentType = '', this.submittedAt, this.rejectionReason = ''}): super._();
  factory _OrderReceiptModel.fromJson(Map<String, dynamic> json) => _$OrderReceiptModelFromJson(json);

@override final  String status;
@override@JsonKey() final  String contentType;
@override final  DateTime? submittedAt;
@override@JsonKey() final  String rejectionReason;

/// Create a copy of OrderReceiptModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderReceiptModelCopyWith<_OrderReceiptModel> get copyWith => __$OrderReceiptModelCopyWithImpl<_OrderReceiptModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderReceiptModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderReceiptModel&&(identical(other.status, status) || other.status == status)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,contentType,submittedAt,rejectionReason);

@override
String toString() {
  return 'OrderReceiptModel(status: $status, contentType: $contentType, submittedAt: $submittedAt, rejectionReason: $rejectionReason)';
}


}

/// @nodoc
abstract mixin class _$OrderReceiptModelCopyWith<$Res> implements $OrderReceiptModelCopyWith<$Res> {
  factory _$OrderReceiptModelCopyWith(_OrderReceiptModel value, $Res Function(_OrderReceiptModel) _then) = __$OrderReceiptModelCopyWithImpl;
@override @useResult
$Res call({
 String status, String contentType, DateTime? submittedAt, String rejectionReason
});




}
/// @nodoc
class __$OrderReceiptModelCopyWithImpl<$Res>
    implements _$OrderReceiptModelCopyWith<$Res> {
  __$OrderReceiptModelCopyWithImpl(this._self, this._then);

  final _OrderReceiptModel _self;
  final $Res Function(_OrderReceiptModel) _then;

/// Create a copy of OrderReceiptModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? contentType = null,Object? submittedAt = freezed,Object? rejectionReason = null,}) {
  return _then(_OrderReceiptModel(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectionReason: null == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PlacedOrderModel {

 String get id; String get number; String get status; String get statusLabel; String get paymentMethod; String get paymentStatus;@JsonKey(fromJson: _money) double get total; String get currency; bool get canCancel; bool get canSubmitReceipt; int get receiptValidationHours; BankDetailsModel? get bankDetails; OrderReceiptModel? get receipt;
/// Create a copy of PlacedOrderModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlacedOrderModelCopyWith<PlacedOrderModel> get copyWith => _$PlacedOrderModelCopyWithImpl<PlacedOrderModel>(this as PlacedOrderModel, _$identity);

  /// Serializes this PlacedOrderModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlacedOrderModel&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusLabel, statusLabel) || other.statusLabel == statusLabel)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.canCancel, canCancel) || other.canCancel == canCancel)&&(identical(other.canSubmitReceipt, canSubmitReceipt) || other.canSubmitReceipt == canSubmitReceipt)&&(identical(other.receiptValidationHours, receiptValidationHours) || other.receiptValidationHours == receiptValidationHours)&&(identical(other.bankDetails, bankDetails) || other.bankDetails == bankDetails)&&(identical(other.receipt, receipt) || other.receipt == receipt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,number,status,statusLabel,paymentMethod,paymentStatus,total,currency,canCancel,canSubmitReceipt,receiptValidationHours,bankDetails,receipt);

@override
String toString() {
  return 'PlacedOrderModel(id: $id, number: $number, status: $status, statusLabel: $statusLabel, paymentMethod: $paymentMethod, paymentStatus: $paymentStatus, total: $total, currency: $currency, canCancel: $canCancel, canSubmitReceipt: $canSubmitReceipt, receiptValidationHours: $receiptValidationHours, bankDetails: $bankDetails, receipt: $receipt)';
}


}

/// @nodoc
abstract mixin class $PlacedOrderModelCopyWith<$Res>  {
  factory $PlacedOrderModelCopyWith(PlacedOrderModel value, $Res Function(PlacedOrderModel) _then) = _$PlacedOrderModelCopyWithImpl;
@useResult
$Res call({
 String id, String number, String status, String statusLabel, String paymentMethod, String paymentStatus,@JsonKey(fromJson: _money) double total, String currency, bool canCancel, bool canSubmitReceipt, int receiptValidationHours, BankDetailsModel? bankDetails, OrderReceiptModel? receipt
});


$BankDetailsModelCopyWith<$Res>? get bankDetails;$OrderReceiptModelCopyWith<$Res>? get receipt;

}
/// @nodoc
class _$PlacedOrderModelCopyWithImpl<$Res>
    implements $PlacedOrderModelCopyWith<$Res> {
  _$PlacedOrderModelCopyWithImpl(this._self, this._then);

  final PlacedOrderModel _self;
  final $Res Function(PlacedOrderModel) _then;

/// Create a copy of PlacedOrderModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? status = null,Object? statusLabel = null,Object? paymentMethod = null,Object? paymentStatus = null,Object? total = null,Object? currency = null,Object? canCancel = null,Object? canSubmitReceipt = null,Object? receiptValidationHours = null,Object? bankDetails = freezed,Object? receipt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,statusLabel: null == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
as String,paymentMethod: null == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as String,paymentStatus: null == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,canCancel: null == canCancel ? _self.canCancel : canCancel // ignore: cast_nullable_to_non_nullable
as bool,canSubmitReceipt: null == canSubmitReceipt ? _self.canSubmitReceipt : canSubmitReceipt // ignore: cast_nullable_to_non_nullable
as bool,receiptValidationHours: null == receiptValidationHours ? _self.receiptValidationHours : receiptValidationHours // ignore: cast_nullable_to_non_nullable
as int,bankDetails: freezed == bankDetails ? _self.bankDetails : bankDetails // ignore: cast_nullable_to_non_nullable
as BankDetailsModel?,receipt: freezed == receipt ? _self.receipt : receipt // ignore: cast_nullable_to_non_nullable
as OrderReceiptModel?,
  ));
}
/// Create a copy of PlacedOrderModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BankDetailsModelCopyWith<$Res>? get bankDetails {
    if (_self.bankDetails == null) {
    return null;
  }

  return $BankDetailsModelCopyWith<$Res>(_self.bankDetails!, (value) {
    return _then(_self.copyWith(bankDetails: value));
  });
}/// Create a copy of PlacedOrderModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderReceiptModelCopyWith<$Res>? get receipt {
    if (_self.receipt == null) {
    return null;
  }

  return $OrderReceiptModelCopyWith<$Res>(_self.receipt!, (value) {
    return _then(_self.copyWith(receipt: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlacedOrderModel].
extension PlacedOrderModelPatterns on PlacedOrderModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlacedOrderModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlacedOrderModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlacedOrderModel value)  $default,){
final _that = this;
switch (_that) {
case _PlacedOrderModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlacedOrderModel value)?  $default,){
final _that = this;
switch (_that) {
case _PlacedOrderModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String number,  String status,  String statusLabel,  String paymentMethod,  String paymentStatus, @JsonKey(fromJson: _money)  double total,  String currency,  bool canCancel,  bool canSubmitReceipt,  int receiptValidationHours,  BankDetailsModel? bankDetails,  OrderReceiptModel? receipt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlacedOrderModel() when $default != null:
return $default(_that.id,_that.number,_that.status,_that.statusLabel,_that.paymentMethod,_that.paymentStatus,_that.total,_that.currency,_that.canCancel,_that.canSubmitReceipt,_that.receiptValidationHours,_that.bankDetails,_that.receipt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String number,  String status,  String statusLabel,  String paymentMethod,  String paymentStatus, @JsonKey(fromJson: _money)  double total,  String currency,  bool canCancel,  bool canSubmitReceipt,  int receiptValidationHours,  BankDetailsModel? bankDetails,  OrderReceiptModel? receipt)  $default,) {final _that = this;
switch (_that) {
case _PlacedOrderModel():
return $default(_that.id,_that.number,_that.status,_that.statusLabel,_that.paymentMethod,_that.paymentStatus,_that.total,_that.currency,_that.canCancel,_that.canSubmitReceipt,_that.receiptValidationHours,_that.bankDetails,_that.receipt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String number,  String status,  String statusLabel,  String paymentMethod,  String paymentStatus, @JsonKey(fromJson: _money)  double total,  String currency,  bool canCancel,  bool canSubmitReceipt,  int receiptValidationHours,  BankDetailsModel? bankDetails,  OrderReceiptModel? receipt)?  $default,) {final _that = this;
switch (_that) {
case _PlacedOrderModel() when $default != null:
return $default(_that.id,_that.number,_that.status,_that.statusLabel,_that.paymentMethod,_that.paymentStatus,_that.total,_that.currency,_that.canCancel,_that.canSubmitReceipt,_that.receiptValidationHours,_that.bankDetails,_that.receipt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _PlacedOrderModel extends PlacedOrderModel {
  const _PlacedOrderModel({required this.id, required this.number, required this.status, this.statusLabel = '', required this.paymentMethod, required this.paymentStatus, @JsonKey(fromJson: _money) required this.total, this.currency = 'DZD', this.canCancel = false, this.canSubmitReceipt = false, this.receiptValidationHours = 24, this.bankDetails, this.receipt}): super._();
  factory _PlacedOrderModel.fromJson(Map<String, dynamic> json) => _$PlacedOrderModelFromJson(json);

@override final  String id;
@override final  String number;
@override final  String status;
@override@JsonKey() final  String statusLabel;
@override final  String paymentMethod;
@override final  String paymentStatus;
@override@JsonKey(fromJson: _money) final  double total;
@override@JsonKey() final  String currency;
@override@JsonKey() final  bool canCancel;
@override@JsonKey() final  bool canSubmitReceipt;
@override@JsonKey() final  int receiptValidationHours;
@override final  BankDetailsModel? bankDetails;
@override final  OrderReceiptModel? receipt;

/// Create a copy of PlacedOrderModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlacedOrderModelCopyWith<_PlacedOrderModel> get copyWith => __$PlacedOrderModelCopyWithImpl<_PlacedOrderModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlacedOrderModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlacedOrderModel&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusLabel, statusLabel) || other.statusLabel == statusLabel)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.canCancel, canCancel) || other.canCancel == canCancel)&&(identical(other.canSubmitReceipt, canSubmitReceipt) || other.canSubmitReceipt == canSubmitReceipt)&&(identical(other.receiptValidationHours, receiptValidationHours) || other.receiptValidationHours == receiptValidationHours)&&(identical(other.bankDetails, bankDetails) || other.bankDetails == bankDetails)&&(identical(other.receipt, receipt) || other.receipt == receipt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,number,status,statusLabel,paymentMethod,paymentStatus,total,currency,canCancel,canSubmitReceipt,receiptValidationHours,bankDetails,receipt);

@override
String toString() {
  return 'PlacedOrderModel(id: $id, number: $number, status: $status, statusLabel: $statusLabel, paymentMethod: $paymentMethod, paymentStatus: $paymentStatus, total: $total, currency: $currency, canCancel: $canCancel, canSubmitReceipt: $canSubmitReceipt, receiptValidationHours: $receiptValidationHours, bankDetails: $bankDetails, receipt: $receipt)';
}


}

/// @nodoc
abstract mixin class _$PlacedOrderModelCopyWith<$Res> implements $PlacedOrderModelCopyWith<$Res> {
  factory _$PlacedOrderModelCopyWith(_PlacedOrderModel value, $Res Function(_PlacedOrderModel) _then) = __$PlacedOrderModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String number, String status, String statusLabel, String paymentMethod, String paymentStatus,@JsonKey(fromJson: _money) double total, String currency, bool canCancel, bool canSubmitReceipt, int receiptValidationHours, BankDetailsModel? bankDetails, OrderReceiptModel? receipt
});


@override $BankDetailsModelCopyWith<$Res>? get bankDetails;@override $OrderReceiptModelCopyWith<$Res>? get receipt;

}
/// @nodoc
class __$PlacedOrderModelCopyWithImpl<$Res>
    implements _$PlacedOrderModelCopyWith<$Res> {
  __$PlacedOrderModelCopyWithImpl(this._self, this._then);

  final _PlacedOrderModel _self;
  final $Res Function(_PlacedOrderModel) _then;

/// Create a copy of PlacedOrderModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? status = null,Object? statusLabel = null,Object? paymentMethod = null,Object? paymentStatus = null,Object? total = null,Object? currency = null,Object? canCancel = null,Object? canSubmitReceipt = null,Object? receiptValidationHours = null,Object? bankDetails = freezed,Object? receipt = freezed,}) {
  return _then(_PlacedOrderModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,statusLabel: null == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
as String,paymentMethod: null == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as String,paymentStatus: null == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,canCancel: null == canCancel ? _self.canCancel : canCancel // ignore: cast_nullable_to_non_nullable
as bool,canSubmitReceipt: null == canSubmitReceipt ? _self.canSubmitReceipt : canSubmitReceipt // ignore: cast_nullable_to_non_nullable
as bool,receiptValidationHours: null == receiptValidationHours ? _self.receiptValidationHours : receiptValidationHours // ignore: cast_nullable_to_non_nullable
as int,bankDetails: freezed == bankDetails ? _self.bankDetails : bankDetails // ignore: cast_nullable_to_non_nullable
as BankDetailsModel?,receipt: freezed == receipt ? _self.receipt : receipt // ignore: cast_nullable_to_non_nullable
as OrderReceiptModel?,
  ));
}

/// Create a copy of PlacedOrderModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BankDetailsModelCopyWith<$Res>? get bankDetails {
    if (_self.bankDetails == null) {
    return null;
  }

  return $BankDetailsModelCopyWith<$Res>(_self.bankDetails!, (value) {
    return _then(_self.copyWith(bankDetails: value));
  });
}/// Create a copy of PlacedOrderModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderReceiptModelCopyWith<$Res>? get receipt {
    if (_self.receipt == null) {
    return null;
  }

  return $OrderReceiptModelCopyWith<$Res>(_self.receipt!, (value) {
    return _then(_self.copyWith(receipt: value));
  });
}
}

// dart format on
