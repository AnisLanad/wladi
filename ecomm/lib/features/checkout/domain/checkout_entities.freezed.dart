// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'checkout_entities.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BankDetails {

 String get bankName; String get ccpAccount; String get rib; String get accountHolder;
/// Create a copy of BankDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BankDetailsCopyWith<BankDetails> get copyWith => _$BankDetailsCopyWithImpl<BankDetails>(this as BankDetails, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BankDetails&&(identical(other.bankName, bankName) || other.bankName == bankName)&&(identical(other.ccpAccount, ccpAccount) || other.ccpAccount == ccpAccount)&&(identical(other.rib, rib) || other.rib == rib)&&(identical(other.accountHolder, accountHolder) || other.accountHolder == accountHolder));
}


@override
int get hashCode => Object.hash(runtimeType,bankName,ccpAccount,rib,accountHolder);

@override
String toString() {
  return 'BankDetails(bankName: $bankName, ccpAccount: $ccpAccount, rib: $rib, accountHolder: $accountHolder)';
}


}

/// @nodoc
abstract mixin class $BankDetailsCopyWith<$Res>  {
  factory $BankDetailsCopyWith(BankDetails value, $Res Function(BankDetails) _then) = _$BankDetailsCopyWithImpl;
@useResult
$Res call({
 String bankName, String ccpAccount, String rib, String accountHolder
});




}
/// @nodoc
class _$BankDetailsCopyWithImpl<$Res>
    implements $BankDetailsCopyWith<$Res> {
  _$BankDetailsCopyWithImpl(this._self, this._then);

  final BankDetails _self;
  final $Res Function(BankDetails) _then;

/// Create a copy of BankDetails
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


/// Adds pattern-matching-related methods to [BankDetails].
extension BankDetailsPatterns on BankDetails {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BankDetails value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BankDetails() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BankDetails value)  $default,){
final _that = this;
switch (_that) {
case _BankDetails():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BankDetails value)?  $default,){
final _that = this;
switch (_that) {
case _BankDetails() when $default != null:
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
case _BankDetails() when $default != null:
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
case _BankDetails():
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
case _BankDetails() when $default != null:
return $default(_that.bankName,_that.ccpAccount,_that.rib,_that.accountHolder);case _:
  return null;

}
}

}

/// @nodoc


class _BankDetails extends BankDetails {
  const _BankDetails({this.bankName = '', this.ccpAccount = '', this.rib = '', this.accountHolder = ''}): super._();
  

@override@JsonKey() final  String bankName;
@override@JsonKey() final  String ccpAccount;
@override@JsonKey() final  String rib;
@override@JsonKey() final  String accountHolder;

/// Create a copy of BankDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BankDetailsCopyWith<_BankDetails> get copyWith => __$BankDetailsCopyWithImpl<_BankDetails>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BankDetails&&(identical(other.bankName, bankName) || other.bankName == bankName)&&(identical(other.ccpAccount, ccpAccount) || other.ccpAccount == ccpAccount)&&(identical(other.rib, rib) || other.rib == rib)&&(identical(other.accountHolder, accountHolder) || other.accountHolder == accountHolder));
}


@override
int get hashCode => Object.hash(runtimeType,bankName,ccpAccount,rib,accountHolder);

@override
String toString() {
  return 'BankDetails(bankName: $bankName, ccpAccount: $ccpAccount, rib: $rib, accountHolder: $accountHolder)';
}


}

/// @nodoc
abstract mixin class _$BankDetailsCopyWith<$Res> implements $BankDetailsCopyWith<$Res> {
  factory _$BankDetailsCopyWith(_BankDetails value, $Res Function(_BankDetails) _then) = __$BankDetailsCopyWithImpl;
@override @useResult
$Res call({
 String bankName, String ccpAccount, String rib, String accountHolder
});




}
/// @nodoc
class __$BankDetailsCopyWithImpl<$Res>
    implements _$BankDetailsCopyWith<$Res> {
  __$BankDetailsCopyWithImpl(this._self, this._then);

  final _BankDetails _self;
  final $Res Function(_BankDetails) _then;

/// Create a copy of BankDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bankName = null,Object? ccpAccount = null,Object? rib = null,Object? accountHolder = null,}) {
  return _then(_BankDetails(
bankName: null == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String,ccpAccount: null == ccpAccount ? _self.ccpAccount : ccpAccount // ignore: cast_nullable_to_non_nullable
as String,rib: null == rib ? _self.rib : rib // ignore: cast_nullable_to_non_nullable
as String,accountHolder: null == accountHolder ? _self.accountHolder : accountHolder // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$PaymentMethodOption {

 PaymentMethod get method; String get label; String get description; bool get enabled;
/// Create a copy of PaymentMethodOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentMethodOptionCopyWith<PaymentMethodOption> get copyWith => _$PaymentMethodOptionCopyWithImpl<PaymentMethodOption>(this as PaymentMethodOption, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentMethodOption&&(identical(other.method, method) || other.method == method)&&(identical(other.label, label) || other.label == label)&&(identical(other.description, description) || other.description == description)&&(identical(other.enabled, enabled) || other.enabled == enabled));
}


@override
int get hashCode => Object.hash(runtimeType,method,label,description,enabled);

@override
String toString() {
  return 'PaymentMethodOption(method: $method, label: $label, description: $description, enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class $PaymentMethodOptionCopyWith<$Res>  {
  factory $PaymentMethodOptionCopyWith(PaymentMethodOption value, $Res Function(PaymentMethodOption) _then) = _$PaymentMethodOptionCopyWithImpl;
@useResult
$Res call({
 PaymentMethod method, String label, String description, bool enabled
});




}
/// @nodoc
class _$PaymentMethodOptionCopyWithImpl<$Res>
    implements $PaymentMethodOptionCopyWith<$Res> {
  _$PaymentMethodOptionCopyWithImpl(this._self, this._then);

  final PaymentMethodOption _self;
  final $Res Function(PaymentMethodOption) _then;

/// Create a copy of PaymentMethodOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? method = null,Object? label = null,Object? description = null,Object? enabled = null,}) {
  return _then(_self.copyWith(
method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as PaymentMethod,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentMethodOption].
extension PaymentMethodOptionPatterns on PaymentMethodOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentMethodOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentMethodOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentMethodOption value)  $default,){
final _that = this;
switch (_that) {
case _PaymentMethodOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentMethodOption value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentMethodOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PaymentMethod method,  String label,  String description,  bool enabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentMethodOption() when $default != null:
return $default(_that.method,_that.label,_that.description,_that.enabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PaymentMethod method,  String label,  String description,  bool enabled)  $default,) {final _that = this;
switch (_that) {
case _PaymentMethodOption():
return $default(_that.method,_that.label,_that.description,_that.enabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PaymentMethod method,  String label,  String description,  bool enabled)?  $default,) {final _that = this;
switch (_that) {
case _PaymentMethodOption() when $default != null:
return $default(_that.method,_that.label,_that.description,_that.enabled);case _:
  return null;

}
}

}

/// @nodoc


class _PaymentMethodOption implements PaymentMethodOption {
  const _PaymentMethodOption({required this.method, required this.label, this.description = '', this.enabled = true});
  

@override final  PaymentMethod method;
@override final  String label;
@override@JsonKey() final  String description;
@override@JsonKey() final  bool enabled;

/// Create a copy of PaymentMethodOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentMethodOptionCopyWith<_PaymentMethodOption> get copyWith => __$PaymentMethodOptionCopyWithImpl<_PaymentMethodOption>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentMethodOption&&(identical(other.method, method) || other.method == method)&&(identical(other.label, label) || other.label == label)&&(identical(other.description, description) || other.description == description)&&(identical(other.enabled, enabled) || other.enabled == enabled));
}


@override
int get hashCode => Object.hash(runtimeType,method,label,description,enabled);

@override
String toString() {
  return 'PaymentMethodOption(method: $method, label: $label, description: $description, enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class _$PaymentMethodOptionCopyWith<$Res> implements $PaymentMethodOptionCopyWith<$Res> {
  factory _$PaymentMethodOptionCopyWith(_PaymentMethodOption value, $Res Function(_PaymentMethodOption) _then) = __$PaymentMethodOptionCopyWithImpl;
@override @useResult
$Res call({
 PaymentMethod method, String label, String description, bool enabled
});




}
/// @nodoc
class __$PaymentMethodOptionCopyWithImpl<$Res>
    implements _$PaymentMethodOptionCopyWith<$Res> {
  __$PaymentMethodOptionCopyWithImpl(this._self, this._then);

  final _PaymentMethodOption _self;
  final $Res Function(_PaymentMethodOption) _then;

/// Create a copy of PaymentMethodOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? method = null,Object? label = null,Object? description = null,Object? enabled = null,}) {
  return _then(_PaymentMethodOption(
method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as PaymentMethod,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$PaymentOptions {

 List<PaymentMethodOption> get methods; BankDetails get bankDetails; int get receiptValidationHours;
/// Create a copy of PaymentOptions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentOptionsCopyWith<PaymentOptions> get copyWith => _$PaymentOptionsCopyWithImpl<PaymentOptions>(this as PaymentOptions, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentOptions&&const DeepCollectionEquality().equals(other.methods, methods)&&(identical(other.bankDetails, bankDetails) || other.bankDetails == bankDetails)&&(identical(other.receiptValidationHours, receiptValidationHours) || other.receiptValidationHours == receiptValidationHours));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(methods),bankDetails,receiptValidationHours);

@override
String toString() {
  return 'PaymentOptions(methods: $methods, bankDetails: $bankDetails, receiptValidationHours: $receiptValidationHours)';
}


}

/// @nodoc
abstract mixin class $PaymentOptionsCopyWith<$Res>  {
  factory $PaymentOptionsCopyWith(PaymentOptions value, $Res Function(PaymentOptions) _then) = _$PaymentOptionsCopyWithImpl;
@useResult
$Res call({
 List<PaymentMethodOption> methods, BankDetails bankDetails, int receiptValidationHours
});


$BankDetailsCopyWith<$Res> get bankDetails;

}
/// @nodoc
class _$PaymentOptionsCopyWithImpl<$Res>
    implements $PaymentOptionsCopyWith<$Res> {
  _$PaymentOptionsCopyWithImpl(this._self, this._then);

  final PaymentOptions _self;
  final $Res Function(PaymentOptions) _then;

/// Create a copy of PaymentOptions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? methods = null,Object? bankDetails = null,Object? receiptValidationHours = null,}) {
  return _then(_self.copyWith(
methods: null == methods ? _self.methods : methods // ignore: cast_nullable_to_non_nullable
as List<PaymentMethodOption>,bankDetails: null == bankDetails ? _self.bankDetails : bankDetails // ignore: cast_nullable_to_non_nullable
as BankDetails,receiptValidationHours: null == receiptValidationHours ? _self.receiptValidationHours : receiptValidationHours // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of PaymentOptions
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BankDetailsCopyWith<$Res> get bankDetails {
  
  return $BankDetailsCopyWith<$Res>(_self.bankDetails, (value) {
    return _then(_self.copyWith(bankDetails: value));
  });
}
}


/// Adds pattern-matching-related methods to [PaymentOptions].
extension PaymentOptionsPatterns on PaymentOptions {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentOptions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentOptions() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentOptions value)  $default,){
final _that = this;
switch (_that) {
case _PaymentOptions():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentOptions value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentOptions() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PaymentMethodOption> methods,  BankDetails bankDetails,  int receiptValidationHours)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentOptions() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PaymentMethodOption> methods,  BankDetails bankDetails,  int receiptValidationHours)  $default,) {final _that = this;
switch (_that) {
case _PaymentOptions():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PaymentMethodOption> methods,  BankDetails bankDetails,  int receiptValidationHours)?  $default,) {final _that = this;
switch (_that) {
case _PaymentOptions() when $default != null:
return $default(_that.methods,_that.bankDetails,_that.receiptValidationHours);case _:
  return null;

}
}

}

/// @nodoc


class _PaymentOptions extends PaymentOptions {
  const _PaymentOptions({required final  List<PaymentMethodOption> methods, this.bankDetails = const BankDetails(), this.receiptValidationHours = 24}): _methods = methods,super._();
  

 final  List<PaymentMethodOption> _methods;
@override List<PaymentMethodOption> get methods {
  if (_methods is EqualUnmodifiableListView) return _methods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_methods);
}

@override@JsonKey() final  BankDetails bankDetails;
@override@JsonKey() final  int receiptValidationHours;

/// Create a copy of PaymentOptions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentOptionsCopyWith<_PaymentOptions> get copyWith => __$PaymentOptionsCopyWithImpl<_PaymentOptions>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentOptions&&const DeepCollectionEquality().equals(other._methods, _methods)&&(identical(other.bankDetails, bankDetails) || other.bankDetails == bankDetails)&&(identical(other.receiptValidationHours, receiptValidationHours) || other.receiptValidationHours == receiptValidationHours));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_methods),bankDetails,receiptValidationHours);

@override
String toString() {
  return 'PaymentOptions(methods: $methods, bankDetails: $bankDetails, receiptValidationHours: $receiptValidationHours)';
}


}

/// @nodoc
abstract mixin class _$PaymentOptionsCopyWith<$Res> implements $PaymentOptionsCopyWith<$Res> {
  factory _$PaymentOptionsCopyWith(_PaymentOptions value, $Res Function(_PaymentOptions) _then) = __$PaymentOptionsCopyWithImpl;
@override @useResult
$Res call({
 List<PaymentMethodOption> methods, BankDetails bankDetails, int receiptValidationHours
});


@override $BankDetailsCopyWith<$Res> get bankDetails;

}
/// @nodoc
class __$PaymentOptionsCopyWithImpl<$Res>
    implements _$PaymentOptionsCopyWith<$Res> {
  __$PaymentOptionsCopyWithImpl(this._self, this._then);

  final _PaymentOptions _self;
  final $Res Function(_PaymentOptions) _then;

/// Create a copy of PaymentOptions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? methods = null,Object? bankDetails = null,Object? receiptValidationHours = null,}) {
  return _then(_PaymentOptions(
methods: null == methods ? _self._methods : methods // ignore: cast_nullable_to_non_nullable
as List<PaymentMethodOption>,bankDetails: null == bankDetails ? _self.bankDetails : bankDetails // ignore: cast_nullable_to_non_nullable
as BankDetails,receiptValidationHours: null == receiptValidationHours ? _self.receiptValidationHours : receiptValidationHours // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of PaymentOptions
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BankDetailsCopyWith<$Res> get bankDetails {
  
  return $BankDetailsCopyWith<$Res>(_self.bankDetails, (value) {
    return _then(_self.copyWith(bankDetails: value));
  });
}
}

/// @nodoc
mixin _$CheckoutRequest {

 String get addressId; DeliveryMode get mode; int? get stopdeskId; String? get stopdeskName; PaymentMethod? get paymentMethod; String? get couponCode;
/// Create a copy of CheckoutRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckoutRequestCopyWith<CheckoutRequest> get copyWith => _$CheckoutRequestCopyWithImpl<CheckoutRequest>(this as CheckoutRequest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutRequest&&(identical(other.addressId, addressId) || other.addressId == addressId)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.stopdeskId, stopdeskId) || other.stopdeskId == stopdeskId)&&(identical(other.stopdeskName, stopdeskName) || other.stopdeskName == stopdeskName)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.couponCode, couponCode) || other.couponCode == couponCode));
}


@override
int get hashCode => Object.hash(runtimeType,addressId,mode,stopdeskId,stopdeskName,paymentMethod,couponCode);

@override
String toString() {
  return 'CheckoutRequest(addressId: $addressId, mode: $mode, stopdeskId: $stopdeskId, stopdeskName: $stopdeskName, paymentMethod: $paymentMethod, couponCode: $couponCode)';
}


}

/// @nodoc
abstract mixin class $CheckoutRequestCopyWith<$Res>  {
  factory $CheckoutRequestCopyWith(CheckoutRequest value, $Res Function(CheckoutRequest) _then) = _$CheckoutRequestCopyWithImpl;
@useResult
$Res call({
 String addressId, DeliveryMode mode, int? stopdeskId, String? stopdeskName, PaymentMethod? paymentMethod, String? couponCode
});




}
/// @nodoc
class _$CheckoutRequestCopyWithImpl<$Res>
    implements $CheckoutRequestCopyWith<$Res> {
  _$CheckoutRequestCopyWithImpl(this._self, this._then);

  final CheckoutRequest _self;
  final $Res Function(CheckoutRequest) _then;

/// Create a copy of CheckoutRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? addressId = null,Object? mode = null,Object? stopdeskId = freezed,Object? stopdeskName = freezed,Object? paymentMethod = freezed,Object? couponCode = freezed,}) {
  return _then(_self.copyWith(
addressId: null == addressId ? _self.addressId : addressId // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as DeliveryMode,stopdeskId: freezed == stopdeskId ? _self.stopdeskId : stopdeskId // ignore: cast_nullable_to_non_nullable
as int?,stopdeskName: freezed == stopdeskName ? _self.stopdeskName : stopdeskName // ignore: cast_nullable_to_non_nullable
as String?,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod?,couponCode: freezed == couponCode ? _self.couponCode : couponCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckoutRequest].
extension CheckoutRequestPatterns on CheckoutRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckoutRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckoutRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckoutRequest value)  $default,){
final _that = this;
switch (_that) {
case _CheckoutRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckoutRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CheckoutRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String addressId,  DeliveryMode mode,  int? stopdeskId,  String? stopdeskName,  PaymentMethod? paymentMethod,  String? couponCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckoutRequest() when $default != null:
return $default(_that.addressId,_that.mode,_that.stopdeskId,_that.stopdeskName,_that.paymentMethod,_that.couponCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String addressId,  DeliveryMode mode,  int? stopdeskId,  String? stopdeskName,  PaymentMethod? paymentMethod,  String? couponCode)  $default,) {final _that = this;
switch (_that) {
case _CheckoutRequest():
return $default(_that.addressId,_that.mode,_that.stopdeskId,_that.stopdeskName,_that.paymentMethod,_that.couponCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String addressId,  DeliveryMode mode,  int? stopdeskId,  String? stopdeskName,  PaymentMethod? paymentMethod,  String? couponCode)?  $default,) {final _that = this;
switch (_that) {
case _CheckoutRequest() when $default != null:
return $default(_that.addressId,_that.mode,_that.stopdeskId,_that.stopdeskName,_that.paymentMethod,_that.couponCode);case _:
  return null;

}
}

}

/// @nodoc


class _CheckoutRequest extends CheckoutRequest {
  const _CheckoutRequest({required this.addressId, this.mode = DeliveryMode.home, this.stopdeskId, this.stopdeskName, this.paymentMethod, this.couponCode}): super._();
  

@override final  String addressId;
@override@JsonKey() final  DeliveryMode mode;
@override final  int? stopdeskId;
@override final  String? stopdeskName;
@override final  PaymentMethod? paymentMethod;
@override final  String? couponCode;

/// Create a copy of CheckoutRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckoutRequestCopyWith<_CheckoutRequest> get copyWith => __$CheckoutRequestCopyWithImpl<_CheckoutRequest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckoutRequest&&(identical(other.addressId, addressId) || other.addressId == addressId)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.stopdeskId, stopdeskId) || other.stopdeskId == stopdeskId)&&(identical(other.stopdeskName, stopdeskName) || other.stopdeskName == stopdeskName)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.couponCode, couponCode) || other.couponCode == couponCode));
}


@override
int get hashCode => Object.hash(runtimeType,addressId,mode,stopdeskId,stopdeskName,paymentMethod,couponCode);

@override
String toString() {
  return 'CheckoutRequest(addressId: $addressId, mode: $mode, stopdeskId: $stopdeskId, stopdeskName: $stopdeskName, paymentMethod: $paymentMethod, couponCode: $couponCode)';
}


}

/// @nodoc
abstract mixin class _$CheckoutRequestCopyWith<$Res> implements $CheckoutRequestCopyWith<$Res> {
  factory _$CheckoutRequestCopyWith(_CheckoutRequest value, $Res Function(_CheckoutRequest) _then) = __$CheckoutRequestCopyWithImpl;
@override @useResult
$Res call({
 String addressId, DeliveryMode mode, int? stopdeskId, String? stopdeskName, PaymentMethod? paymentMethod, String? couponCode
});




}
/// @nodoc
class __$CheckoutRequestCopyWithImpl<$Res>
    implements _$CheckoutRequestCopyWith<$Res> {
  __$CheckoutRequestCopyWithImpl(this._self, this._then);

  final _CheckoutRequest _self;
  final $Res Function(_CheckoutRequest) _then;

/// Create a copy of CheckoutRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? addressId = null,Object? mode = null,Object? stopdeskId = freezed,Object? stopdeskName = freezed,Object? paymentMethod = freezed,Object? couponCode = freezed,}) {
  return _then(_CheckoutRequest(
addressId: null == addressId ? _self.addressId : addressId // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as DeliveryMode,stopdeskId: freezed == stopdeskId ? _self.stopdeskId : stopdeskId // ignore: cast_nullable_to_non_nullable
as int?,stopdeskName: freezed == stopdeskName ? _self.stopdeskName : stopdeskName // ignore: cast_nullable_to_non_nullable
as String?,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod?,couponCode: freezed == couponCode ? _self.couponCode : couponCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$CheckoutLine {

 String get productName; String get categoryName; String? get thumbnail; String? get size; String? get color; int get quantity; double get unitPrice; double get lineTotal;
/// Create a copy of CheckoutLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckoutLineCopyWith<CheckoutLine> get copyWith => _$CheckoutLineCopyWithImpl<CheckoutLine>(this as CheckoutLine, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutLine&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&(identical(other.size, size) || other.size == size)&&(identical(other.color, color) || other.color == color)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal));
}


@override
int get hashCode => Object.hash(runtimeType,productName,categoryName,thumbnail,size,color,quantity,unitPrice,lineTotal);

@override
String toString() {
  return 'CheckoutLine(productName: $productName, categoryName: $categoryName, thumbnail: $thumbnail, size: $size, color: $color, quantity: $quantity, unitPrice: $unitPrice, lineTotal: $lineTotal)';
}


}

/// @nodoc
abstract mixin class $CheckoutLineCopyWith<$Res>  {
  factory $CheckoutLineCopyWith(CheckoutLine value, $Res Function(CheckoutLine) _then) = _$CheckoutLineCopyWithImpl;
@useResult
$Res call({
 String productName, String categoryName, String? thumbnail, String? size, String? color, int quantity, double unitPrice, double lineTotal
});




}
/// @nodoc
class _$CheckoutLineCopyWithImpl<$Res>
    implements $CheckoutLineCopyWith<$Res> {
  _$CheckoutLineCopyWithImpl(this._self, this._then);

  final CheckoutLine _self;
  final $Res Function(CheckoutLine) _then;

/// Create a copy of CheckoutLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productName = null,Object? categoryName = null,Object? thumbnail = freezed,Object? size = freezed,Object? color = freezed,Object? quantity = null,Object? unitPrice = null,Object? lineTotal = null,}) {
  return _then(_self.copyWith(
productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,categoryName: null == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckoutLine].
extension CheckoutLinePatterns on CheckoutLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckoutLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckoutLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckoutLine value)  $default,){
final _that = this;
switch (_that) {
case _CheckoutLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckoutLine value)?  $default,){
final _that = this;
switch (_that) {
case _CheckoutLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String productName,  String categoryName,  String? thumbnail,  String? size,  String? color,  int quantity,  double unitPrice,  double lineTotal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckoutLine() when $default != null:
return $default(_that.productName,_that.categoryName,_that.thumbnail,_that.size,_that.color,_that.quantity,_that.unitPrice,_that.lineTotal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String productName,  String categoryName,  String? thumbnail,  String? size,  String? color,  int quantity,  double unitPrice,  double lineTotal)  $default,) {final _that = this;
switch (_that) {
case _CheckoutLine():
return $default(_that.productName,_that.categoryName,_that.thumbnail,_that.size,_that.color,_that.quantity,_that.unitPrice,_that.lineTotal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String productName,  String categoryName,  String? thumbnail,  String? size,  String? color,  int quantity,  double unitPrice,  double lineTotal)?  $default,) {final _that = this;
switch (_that) {
case _CheckoutLine() when $default != null:
return $default(_that.productName,_that.categoryName,_that.thumbnail,_that.size,_that.color,_that.quantity,_that.unitPrice,_that.lineTotal);case _:
  return null;

}
}

}

/// @nodoc


class _CheckoutLine implements CheckoutLine {
  const _CheckoutLine({required this.productName, this.categoryName = '', this.thumbnail, this.size, this.color, required this.quantity, required this.unitPrice, required this.lineTotal});
  

@override final  String productName;
@override@JsonKey() final  String categoryName;
@override final  String? thumbnail;
@override final  String? size;
@override final  String? color;
@override final  int quantity;
@override final  double unitPrice;
@override final  double lineTotal;

/// Create a copy of CheckoutLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckoutLineCopyWith<_CheckoutLine> get copyWith => __$CheckoutLineCopyWithImpl<_CheckoutLine>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckoutLine&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&(identical(other.size, size) || other.size == size)&&(identical(other.color, color) || other.color == color)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal));
}


@override
int get hashCode => Object.hash(runtimeType,productName,categoryName,thumbnail,size,color,quantity,unitPrice,lineTotal);

@override
String toString() {
  return 'CheckoutLine(productName: $productName, categoryName: $categoryName, thumbnail: $thumbnail, size: $size, color: $color, quantity: $quantity, unitPrice: $unitPrice, lineTotal: $lineTotal)';
}


}

/// @nodoc
abstract mixin class _$CheckoutLineCopyWith<$Res> implements $CheckoutLineCopyWith<$Res> {
  factory _$CheckoutLineCopyWith(_CheckoutLine value, $Res Function(_CheckoutLine) _then) = __$CheckoutLineCopyWithImpl;
@override @useResult
$Res call({
 String productName, String categoryName, String? thumbnail, String? size, String? color, int quantity, double unitPrice, double lineTotal
});




}
/// @nodoc
class __$CheckoutLineCopyWithImpl<$Res>
    implements _$CheckoutLineCopyWith<$Res> {
  __$CheckoutLineCopyWithImpl(this._self, this._then);

  final _CheckoutLine _self;
  final $Res Function(_CheckoutLine) _then;

/// Create a copy of CheckoutLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productName = null,Object? categoryName = null,Object? thumbnail = freezed,Object? size = freezed,Object? color = freezed,Object? quantity = null,Object? unitPrice = null,Object? lineTotal = null,}) {
  return _then(_CheckoutLine(
productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,categoryName: null == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
mixin _$CheckoutAddress {

 String get id; String get fullName; String get phone; String get line;
/// Create a copy of CheckoutAddress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckoutAddressCopyWith<CheckoutAddress> get copyWith => _$CheckoutAddressCopyWithImpl<CheckoutAddress>(this as CheckoutAddress, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutAddress&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.line, line) || other.line == line));
}


@override
int get hashCode => Object.hash(runtimeType,id,fullName,phone,line);

@override
String toString() {
  return 'CheckoutAddress(id: $id, fullName: $fullName, phone: $phone, line: $line)';
}


}

/// @nodoc
abstract mixin class $CheckoutAddressCopyWith<$Res>  {
  factory $CheckoutAddressCopyWith(CheckoutAddress value, $Res Function(CheckoutAddress) _then) = _$CheckoutAddressCopyWithImpl;
@useResult
$Res call({
 String id, String fullName, String phone, String line
});




}
/// @nodoc
class _$CheckoutAddressCopyWithImpl<$Res>
    implements $CheckoutAddressCopyWith<$Res> {
  _$CheckoutAddressCopyWithImpl(this._self, this._then);

  final CheckoutAddress _self;
  final $Res Function(CheckoutAddress) _then;

/// Create a copy of CheckoutAddress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,Object? phone = null,Object? line = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,line: null == line ? _self.line : line // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckoutAddress].
extension CheckoutAddressPatterns on CheckoutAddress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckoutAddress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckoutAddress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckoutAddress value)  $default,){
final _that = this;
switch (_that) {
case _CheckoutAddress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckoutAddress value)?  $default,){
final _that = this;
switch (_that) {
case _CheckoutAddress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String fullName,  String phone,  String line)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckoutAddress() when $default != null:
return $default(_that.id,_that.fullName,_that.phone,_that.line);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String fullName,  String phone,  String line)  $default,) {final _that = this;
switch (_that) {
case _CheckoutAddress():
return $default(_that.id,_that.fullName,_that.phone,_that.line);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String fullName,  String phone,  String line)?  $default,) {final _that = this;
switch (_that) {
case _CheckoutAddress() when $default != null:
return $default(_that.id,_that.fullName,_that.phone,_that.line);case _:
  return null;

}
}

}

/// @nodoc


class _CheckoutAddress implements CheckoutAddress {
  const _CheckoutAddress({required this.id, required this.fullName, required this.phone, required this.line});
  

@override final  String id;
@override final  String fullName;
@override final  String phone;
@override final  String line;

/// Create a copy of CheckoutAddress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckoutAddressCopyWith<_CheckoutAddress> get copyWith => __$CheckoutAddressCopyWithImpl<_CheckoutAddress>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckoutAddress&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.line, line) || other.line == line));
}


@override
int get hashCode => Object.hash(runtimeType,id,fullName,phone,line);

@override
String toString() {
  return 'CheckoutAddress(id: $id, fullName: $fullName, phone: $phone, line: $line)';
}


}

/// @nodoc
abstract mixin class _$CheckoutAddressCopyWith<$Res> implements $CheckoutAddressCopyWith<$Res> {
  factory _$CheckoutAddressCopyWith(_CheckoutAddress value, $Res Function(_CheckoutAddress) _then) = __$CheckoutAddressCopyWithImpl;
@override @useResult
$Res call({
 String id, String fullName, String phone, String line
});




}
/// @nodoc
class __$CheckoutAddressCopyWithImpl<$Res>
    implements _$CheckoutAddressCopyWith<$Res> {
  __$CheckoutAddressCopyWithImpl(this._self, this._then);

  final _CheckoutAddress _self;
  final $Res Function(_CheckoutAddress) _then;

/// Create a copy of CheckoutAddress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,Object? phone = null,Object? line = null,}) {
  return _then(_CheckoutAddress(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,line: null == line ? _self.line : line // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$CheckoutSummary {

 int get itemCount; double get subtotal; double get shippingFee; double get tax; double get discount; String get discountLabel; String get couponCode;/// Code « livraison offerte » : la remise couvre les frais de livraison.
 bool get couponFreeShipping; double get total; String get currency;
/// Create a copy of CheckoutSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckoutSummaryCopyWith<CheckoutSummary> get copyWith => _$CheckoutSummaryCopyWithImpl<CheckoutSummary>(this as CheckoutSummary, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutSummary&&(identical(other.itemCount, itemCount) || other.itemCount == itemCount)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.shippingFee, shippingFee) || other.shippingFee == shippingFee)&&(identical(other.tax, tax) || other.tax == tax)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.discountLabel, discountLabel) || other.discountLabel == discountLabel)&&(identical(other.couponCode, couponCode) || other.couponCode == couponCode)&&(identical(other.couponFreeShipping, couponFreeShipping) || other.couponFreeShipping == couponFreeShipping)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency));
}


@override
int get hashCode => Object.hash(runtimeType,itemCount,subtotal,shippingFee,tax,discount,discountLabel,couponCode,couponFreeShipping,total,currency);

@override
String toString() {
  return 'CheckoutSummary(itemCount: $itemCount, subtotal: $subtotal, shippingFee: $shippingFee, tax: $tax, discount: $discount, discountLabel: $discountLabel, couponCode: $couponCode, couponFreeShipping: $couponFreeShipping, total: $total, currency: $currency)';
}


}

/// @nodoc
abstract mixin class $CheckoutSummaryCopyWith<$Res>  {
  factory $CheckoutSummaryCopyWith(CheckoutSummary value, $Res Function(CheckoutSummary) _then) = _$CheckoutSummaryCopyWithImpl;
@useResult
$Res call({
 int itemCount, double subtotal, double shippingFee, double tax, double discount, String discountLabel, String couponCode, bool couponFreeShipping, double total, String currency
});




}
/// @nodoc
class _$CheckoutSummaryCopyWithImpl<$Res>
    implements $CheckoutSummaryCopyWith<$Res> {
  _$CheckoutSummaryCopyWithImpl(this._self, this._then);

  final CheckoutSummary _self;
  final $Res Function(CheckoutSummary) _then;

/// Create a copy of CheckoutSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itemCount = null,Object? subtotal = null,Object? shippingFee = null,Object? tax = null,Object? discount = null,Object? discountLabel = null,Object? couponCode = null,Object? couponFreeShipping = null,Object? total = null,Object? currency = null,}) {
  return _then(_self.copyWith(
itemCount: null == itemCount ? _self.itemCount : itemCount // ignore: cast_nullable_to_non_nullable
as int,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as double,shippingFee: null == shippingFee ? _self.shippingFee : shippingFee // ignore: cast_nullable_to_non_nullable
as double,tax: null == tax ? _self.tax : tax // ignore: cast_nullable_to_non_nullable
as double,discount: null == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as double,discountLabel: null == discountLabel ? _self.discountLabel : discountLabel // ignore: cast_nullable_to_non_nullable
as String,couponCode: null == couponCode ? _self.couponCode : couponCode // ignore: cast_nullable_to_non_nullable
as String,couponFreeShipping: null == couponFreeShipping ? _self.couponFreeShipping : couponFreeShipping // ignore: cast_nullable_to_non_nullable
as bool,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckoutSummary].
extension CheckoutSummaryPatterns on CheckoutSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckoutSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckoutSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckoutSummary value)  $default,){
final _that = this;
switch (_that) {
case _CheckoutSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckoutSummary value)?  $default,){
final _that = this;
switch (_that) {
case _CheckoutSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int itemCount,  double subtotal,  double shippingFee,  double tax,  double discount,  String discountLabel,  String couponCode,  bool couponFreeShipping,  double total,  String currency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckoutSummary() when $default != null:
return $default(_that.itemCount,_that.subtotal,_that.shippingFee,_that.tax,_that.discount,_that.discountLabel,_that.couponCode,_that.couponFreeShipping,_that.total,_that.currency);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int itemCount,  double subtotal,  double shippingFee,  double tax,  double discount,  String discountLabel,  String couponCode,  bool couponFreeShipping,  double total,  String currency)  $default,) {final _that = this;
switch (_that) {
case _CheckoutSummary():
return $default(_that.itemCount,_that.subtotal,_that.shippingFee,_that.tax,_that.discount,_that.discountLabel,_that.couponCode,_that.couponFreeShipping,_that.total,_that.currency);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int itemCount,  double subtotal,  double shippingFee,  double tax,  double discount,  String discountLabel,  String couponCode,  bool couponFreeShipping,  double total,  String currency)?  $default,) {final _that = this;
switch (_that) {
case _CheckoutSummary() when $default != null:
return $default(_that.itemCount,_that.subtotal,_that.shippingFee,_that.tax,_that.discount,_that.discountLabel,_that.couponCode,_that.couponFreeShipping,_that.total,_that.currency);case _:
  return null;

}
}

}

/// @nodoc


class _CheckoutSummary implements CheckoutSummary {
  const _CheckoutSummary({required this.itemCount, required this.subtotal, required this.shippingFee, this.tax = 0, this.discount = 0, this.discountLabel = '', this.couponCode = '', this.couponFreeShipping = false, required this.total, this.currency = 'DZD'});
  

@override final  int itemCount;
@override final  double subtotal;
@override final  double shippingFee;
@override@JsonKey() final  double tax;
@override@JsonKey() final  double discount;
@override@JsonKey() final  String discountLabel;
@override@JsonKey() final  String couponCode;
/// Code « livraison offerte » : la remise couvre les frais de livraison.
@override@JsonKey() final  bool couponFreeShipping;
@override final  double total;
@override@JsonKey() final  String currency;

/// Create a copy of CheckoutSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckoutSummaryCopyWith<_CheckoutSummary> get copyWith => __$CheckoutSummaryCopyWithImpl<_CheckoutSummary>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckoutSummary&&(identical(other.itemCount, itemCount) || other.itemCount == itemCount)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.shippingFee, shippingFee) || other.shippingFee == shippingFee)&&(identical(other.tax, tax) || other.tax == tax)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.discountLabel, discountLabel) || other.discountLabel == discountLabel)&&(identical(other.couponCode, couponCode) || other.couponCode == couponCode)&&(identical(other.couponFreeShipping, couponFreeShipping) || other.couponFreeShipping == couponFreeShipping)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency));
}


@override
int get hashCode => Object.hash(runtimeType,itemCount,subtotal,shippingFee,tax,discount,discountLabel,couponCode,couponFreeShipping,total,currency);

@override
String toString() {
  return 'CheckoutSummary(itemCount: $itemCount, subtotal: $subtotal, shippingFee: $shippingFee, tax: $tax, discount: $discount, discountLabel: $discountLabel, couponCode: $couponCode, couponFreeShipping: $couponFreeShipping, total: $total, currency: $currency)';
}


}

/// @nodoc
abstract mixin class _$CheckoutSummaryCopyWith<$Res> implements $CheckoutSummaryCopyWith<$Res> {
  factory _$CheckoutSummaryCopyWith(_CheckoutSummary value, $Res Function(_CheckoutSummary) _then) = __$CheckoutSummaryCopyWithImpl;
@override @useResult
$Res call({
 int itemCount, double subtotal, double shippingFee, double tax, double discount, String discountLabel, String couponCode, bool couponFreeShipping, double total, String currency
});




}
/// @nodoc
class __$CheckoutSummaryCopyWithImpl<$Res>
    implements _$CheckoutSummaryCopyWith<$Res> {
  __$CheckoutSummaryCopyWithImpl(this._self, this._then);

  final _CheckoutSummary _self;
  final $Res Function(_CheckoutSummary) _then;

/// Create a copy of CheckoutSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itemCount = null,Object? subtotal = null,Object? shippingFee = null,Object? tax = null,Object? discount = null,Object? discountLabel = null,Object? couponCode = null,Object? couponFreeShipping = null,Object? total = null,Object? currency = null,}) {
  return _then(_CheckoutSummary(
itemCount: null == itemCount ? _self.itemCount : itemCount // ignore: cast_nullable_to_non_nullable
as int,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as double,shippingFee: null == shippingFee ? _self.shippingFee : shippingFee // ignore: cast_nullable_to_non_nullable
as double,tax: null == tax ? _self.tax : tax // ignore: cast_nullable_to_non_nullable
as double,discount: null == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as double,discountLabel: null == discountLabel ? _self.discountLabel : discountLabel // ignore: cast_nullable_to_non_nullable
as String,couponCode: null == couponCode ? _self.couponCode : couponCode // ignore: cast_nullable_to_non_nullable
as String,couponFreeShipping: null == couponFreeShipping ? _self.couponFreeShipping : couponFreeShipping // ignore: cast_nullable_to_non_nullable
as bool,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$CheckoutPreview {

 List<CheckoutLine> get lines; CheckoutAddress get address; DeliveryMode get mode; bool get freeShipping; String get deliveryDays; String? get stopdeskName; PaymentMethod? get paymentMethod; CheckoutSummary get summary; PaymentOptions get payment;
/// Create a copy of CheckoutPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckoutPreviewCopyWith<CheckoutPreview> get copyWith => _$CheckoutPreviewCopyWithImpl<CheckoutPreview>(this as CheckoutPreview, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutPreview&&const DeepCollectionEquality().equals(other.lines, lines)&&(identical(other.address, address) || other.address == address)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.freeShipping, freeShipping) || other.freeShipping == freeShipping)&&(identical(other.deliveryDays, deliveryDays) || other.deliveryDays == deliveryDays)&&(identical(other.stopdeskName, stopdeskName) || other.stopdeskName == stopdeskName)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.payment, payment) || other.payment == payment));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(lines),address,mode,freeShipping,deliveryDays,stopdeskName,paymentMethod,summary,payment);

@override
String toString() {
  return 'CheckoutPreview(lines: $lines, address: $address, mode: $mode, freeShipping: $freeShipping, deliveryDays: $deliveryDays, stopdeskName: $stopdeskName, paymentMethod: $paymentMethod, summary: $summary, payment: $payment)';
}


}

/// @nodoc
abstract mixin class $CheckoutPreviewCopyWith<$Res>  {
  factory $CheckoutPreviewCopyWith(CheckoutPreview value, $Res Function(CheckoutPreview) _then) = _$CheckoutPreviewCopyWithImpl;
@useResult
$Res call({
 List<CheckoutLine> lines, CheckoutAddress address, DeliveryMode mode, bool freeShipping, String deliveryDays, String? stopdeskName, PaymentMethod? paymentMethod, CheckoutSummary summary, PaymentOptions payment
});


$CheckoutAddressCopyWith<$Res> get address;$CheckoutSummaryCopyWith<$Res> get summary;$PaymentOptionsCopyWith<$Res> get payment;

}
/// @nodoc
class _$CheckoutPreviewCopyWithImpl<$Res>
    implements $CheckoutPreviewCopyWith<$Res> {
  _$CheckoutPreviewCopyWithImpl(this._self, this._then);

  final CheckoutPreview _self;
  final $Res Function(CheckoutPreview) _then;

/// Create a copy of CheckoutPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lines = null,Object? address = null,Object? mode = null,Object? freeShipping = null,Object? deliveryDays = null,Object? stopdeskName = freezed,Object? paymentMethod = freezed,Object? summary = null,Object? payment = null,}) {
  return _then(_self.copyWith(
lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<CheckoutLine>,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as CheckoutAddress,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as DeliveryMode,freeShipping: null == freeShipping ? _self.freeShipping : freeShipping // ignore: cast_nullable_to_non_nullable
as bool,deliveryDays: null == deliveryDays ? _self.deliveryDays : deliveryDays // ignore: cast_nullable_to_non_nullable
as String,stopdeskName: freezed == stopdeskName ? _self.stopdeskName : stopdeskName // ignore: cast_nullable_to_non_nullable
as String?,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod?,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as CheckoutSummary,payment: null == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as PaymentOptions,
  ));
}
/// Create a copy of CheckoutPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CheckoutAddressCopyWith<$Res> get address {
  
  return $CheckoutAddressCopyWith<$Res>(_self.address, (value) {
    return _then(_self.copyWith(address: value));
  });
}/// Create a copy of CheckoutPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CheckoutSummaryCopyWith<$Res> get summary {
  
  return $CheckoutSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of CheckoutPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentOptionsCopyWith<$Res> get payment {
  
  return $PaymentOptionsCopyWith<$Res>(_self.payment, (value) {
    return _then(_self.copyWith(payment: value));
  });
}
}


/// Adds pattern-matching-related methods to [CheckoutPreview].
extension CheckoutPreviewPatterns on CheckoutPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckoutPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckoutPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckoutPreview value)  $default,){
final _that = this;
switch (_that) {
case _CheckoutPreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckoutPreview value)?  $default,){
final _that = this;
switch (_that) {
case _CheckoutPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CheckoutLine> lines,  CheckoutAddress address,  DeliveryMode mode,  bool freeShipping,  String deliveryDays,  String? stopdeskName,  PaymentMethod? paymentMethod,  CheckoutSummary summary,  PaymentOptions payment)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckoutPreview() when $default != null:
return $default(_that.lines,_that.address,_that.mode,_that.freeShipping,_that.deliveryDays,_that.stopdeskName,_that.paymentMethod,_that.summary,_that.payment);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CheckoutLine> lines,  CheckoutAddress address,  DeliveryMode mode,  bool freeShipping,  String deliveryDays,  String? stopdeskName,  PaymentMethod? paymentMethod,  CheckoutSummary summary,  PaymentOptions payment)  $default,) {final _that = this;
switch (_that) {
case _CheckoutPreview():
return $default(_that.lines,_that.address,_that.mode,_that.freeShipping,_that.deliveryDays,_that.stopdeskName,_that.paymentMethod,_that.summary,_that.payment);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CheckoutLine> lines,  CheckoutAddress address,  DeliveryMode mode,  bool freeShipping,  String deliveryDays,  String? stopdeskName,  PaymentMethod? paymentMethod,  CheckoutSummary summary,  PaymentOptions payment)?  $default,) {final _that = this;
switch (_that) {
case _CheckoutPreview() when $default != null:
return $default(_that.lines,_that.address,_that.mode,_that.freeShipping,_that.deliveryDays,_that.stopdeskName,_that.paymentMethod,_that.summary,_that.payment);case _:
  return null;

}
}

}

/// @nodoc


class _CheckoutPreview implements CheckoutPreview {
  const _CheckoutPreview({required final  List<CheckoutLine> lines, required this.address, required this.mode, this.freeShipping = false, this.deliveryDays = '', this.stopdeskName, this.paymentMethod, required this.summary, required this.payment}): _lines = lines;
  

 final  List<CheckoutLine> _lines;
@override List<CheckoutLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

@override final  CheckoutAddress address;
@override final  DeliveryMode mode;
@override@JsonKey() final  bool freeShipping;
@override@JsonKey() final  String deliveryDays;
@override final  String? stopdeskName;
@override final  PaymentMethod? paymentMethod;
@override final  CheckoutSummary summary;
@override final  PaymentOptions payment;

/// Create a copy of CheckoutPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckoutPreviewCopyWith<_CheckoutPreview> get copyWith => __$CheckoutPreviewCopyWithImpl<_CheckoutPreview>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckoutPreview&&const DeepCollectionEquality().equals(other._lines, _lines)&&(identical(other.address, address) || other.address == address)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.freeShipping, freeShipping) || other.freeShipping == freeShipping)&&(identical(other.deliveryDays, deliveryDays) || other.deliveryDays == deliveryDays)&&(identical(other.stopdeskName, stopdeskName) || other.stopdeskName == stopdeskName)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.payment, payment) || other.payment == payment));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_lines),address,mode,freeShipping,deliveryDays,stopdeskName,paymentMethod,summary,payment);

@override
String toString() {
  return 'CheckoutPreview(lines: $lines, address: $address, mode: $mode, freeShipping: $freeShipping, deliveryDays: $deliveryDays, stopdeskName: $stopdeskName, paymentMethod: $paymentMethod, summary: $summary, payment: $payment)';
}


}

/// @nodoc
abstract mixin class _$CheckoutPreviewCopyWith<$Res> implements $CheckoutPreviewCopyWith<$Res> {
  factory _$CheckoutPreviewCopyWith(_CheckoutPreview value, $Res Function(_CheckoutPreview) _then) = __$CheckoutPreviewCopyWithImpl;
@override @useResult
$Res call({
 List<CheckoutLine> lines, CheckoutAddress address, DeliveryMode mode, bool freeShipping, String deliveryDays, String? stopdeskName, PaymentMethod? paymentMethod, CheckoutSummary summary, PaymentOptions payment
});


@override $CheckoutAddressCopyWith<$Res> get address;@override $CheckoutSummaryCopyWith<$Res> get summary;@override $PaymentOptionsCopyWith<$Res> get payment;

}
/// @nodoc
class __$CheckoutPreviewCopyWithImpl<$Res>
    implements _$CheckoutPreviewCopyWith<$Res> {
  __$CheckoutPreviewCopyWithImpl(this._self, this._then);

  final _CheckoutPreview _self;
  final $Res Function(_CheckoutPreview) _then;

/// Create a copy of CheckoutPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lines = null,Object? address = null,Object? mode = null,Object? freeShipping = null,Object? deliveryDays = null,Object? stopdeskName = freezed,Object? paymentMethod = freezed,Object? summary = null,Object? payment = null,}) {
  return _then(_CheckoutPreview(
lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<CheckoutLine>,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as CheckoutAddress,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as DeliveryMode,freeShipping: null == freeShipping ? _self.freeShipping : freeShipping // ignore: cast_nullable_to_non_nullable
as bool,deliveryDays: null == deliveryDays ? _self.deliveryDays : deliveryDays // ignore: cast_nullable_to_non_nullable
as String,stopdeskName: freezed == stopdeskName ? _self.stopdeskName : stopdeskName // ignore: cast_nullable_to_non_nullable
as String?,paymentMethod: freezed == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod?,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as CheckoutSummary,payment: null == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as PaymentOptions,
  ));
}

/// Create a copy of CheckoutPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CheckoutAddressCopyWith<$Res> get address {
  
  return $CheckoutAddressCopyWith<$Res>(_self.address, (value) {
    return _then(_self.copyWith(address: value));
  });
}/// Create a copy of CheckoutPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CheckoutSummaryCopyWith<$Res> get summary {
  
  return $CheckoutSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of CheckoutPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentOptionsCopyWith<$Res> get payment {
  
  return $PaymentOptionsCopyWith<$Res>(_self.payment, (value) {
    return _then(_self.copyWith(payment: value));
  });
}
}

/// @nodoc
mixin _$OrderReceipt {

 ReceiptStatus get status; String get contentType; DateTime? get submittedAt; String get rejectionReason;
/// Create a copy of OrderReceipt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderReceiptCopyWith<OrderReceipt> get copyWith => _$OrderReceiptCopyWithImpl<OrderReceipt>(this as OrderReceipt, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderReceipt&&(identical(other.status, status) || other.status == status)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason));
}


@override
int get hashCode => Object.hash(runtimeType,status,contentType,submittedAt,rejectionReason);

@override
String toString() {
  return 'OrderReceipt(status: $status, contentType: $contentType, submittedAt: $submittedAt, rejectionReason: $rejectionReason)';
}


}

/// @nodoc
abstract mixin class $OrderReceiptCopyWith<$Res>  {
  factory $OrderReceiptCopyWith(OrderReceipt value, $Res Function(OrderReceipt) _then) = _$OrderReceiptCopyWithImpl;
@useResult
$Res call({
 ReceiptStatus status, String contentType, DateTime? submittedAt, String rejectionReason
});




}
/// @nodoc
class _$OrderReceiptCopyWithImpl<$Res>
    implements $OrderReceiptCopyWith<$Res> {
  _$OrderReceiptCopyWithImpl(this._self, this._then);

  final OrderReceipt _self;
  final $Res Function(OrderReceipt) _then;

/// Create a copy of OrderReceipt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? contentType = null,Object? submittedAt = freezed,Object? rejectionReason = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReceiptStatus,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectionReason: null == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderReceipt].
extension OrderReceiptPatterns on OrderReceipt {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderReceipt value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderReceipt() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderReceipt value)  $default,){
final _that = this;
switch (_that) {
case _OrderReceipt():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderReceipt value)?  $default,){
final _that = this;
switch (_that) {
case _OrderReceipt() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ReceiptStatus status,  String contentType,  DateTime? submittedAt,  String rejectionReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderReceipt() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ReceiptStatus status,  String contentType,  DateTime? submittedAt,  String rejectionReason)  $default,) {final _that = this;
switch (_that) {
case _OrderReceipt():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ReceiptStatus status,  String contentType,  DateTime? submittedAt,  String rejectionReason)?  $default,) {final _that = this;
switch (_that) {
case _OrderReceipt() when $default != null:
return $default(_that.status,_that.contentType,_that.submittedAt,_that.rejectionReason);case _:
  return null;

}
}

}

/// @nodoc


class _OrderReceipt implements OrderReceipt {
  const _OrderReceipt({required this.status, this.contentType = '', this.submittedAt, this.rejectionReason = ''});
  

@override final  ReceiptStatus status;
@override@JsonKey() final  String contentType;
@override final  DateTime? submittedAt;
@override@JsonKey() final  String rejectionReason;

/// Create a copy of OrderReceipt
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderReceiptCopyWith<_OrderReceipt> get copyWith => __$OrderReceiptCopyWithImpl<_OrderReceipt>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderReceipt&&(identical(other.status, status) || other.status == status)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason));
}


@override
int get hashCode => Object.hash(runtimeType,status,contentType,submittedAt,rejectionReason);

@override
String toString() {
  return 'OrderReceipt(status: $status, contentType: $contentType, submittedAt: $submittedAt, rejectionReason: $rejectionReason)';
}


}

/// @nodoc
abstract mixin class _$OrderReceiptCopyWith<$Res> implements $OrderReceiptCopyWith<$Res> {
  factory _$OrderReceiptCopyWith(_OrderReceipt value, $Res Function(_OrderReceipt) _then) = __$OrderReceiptCopyWithImpl;
@override @useResult
$Res call({
 ReceiptStatus status, String contentType, DateTime? submittedAt, String rejectionReason
});




}
/// @nodoc
class __$OrderReceiptCopyWithImpl<$Res>
    implements _$OrderReceiptCopyWith<$Res> {
  __$OrderReceiptCopyWithImpl(this._self, this._then);

  final _OrderReceipt _self;
  final $Res Function(_OrderReceipt) _then;

/// Create a copy of OrderReceipt
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? contentType = null,Object? submittedAt = freezed,Object? rejectionReason = null,}) {
  return _then(_OrderReceipt(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReceiptStatus,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,submittedAt: freezed == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rejectionReason: null == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$PlacedOrder {

 String get id; String get number; String get status; String get statusLabel; PaymentMethod get paymentMethod; String get paymentStatus; double get total; String get currency; bool get canCancel; bool get canSubmitReceipt; int get receiptValidationHours; BankDetails? get bankDetails; OrderReceipt? get receipt;
/// Create a copy of PlacedOrder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlacedOrderCopyWith<PlacedOrder> get copyWith => _$PlacedOrderCopyWithImpl<PlacedOrder>(this as PlacedOrder, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlacedOrder&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusLabel, statusLabel) || other.statusLabel == statusLabel)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.canCancel, canCancel) || other.canCancel == canCancel)&&(identical(other.canSubmitReceipt, canSubmitReceipt) || other.canSubmitReceipt == canSubmitReceipt)&&(identical(other.receiptValidationHours, receiptValidationHours) || other.receiptValidationHours == receiptValidationHours)&&(identical(other.bankDetails, bankDetails) || other.bankDetails == bankDetails)&&(identical(other.receipt, receipt) || other.receipt == receipt));
}


@override
int get hashCode => Object.hash(runtimeType,id,number,status,statusLabel,paymentMethod,paymentStatus,total,currency,canCancel,canSubmitReceipt,receiptValidationHours,bankDetails,receipt);

@override
String toString() {
  return 'PlacedOrder(id: $id, number: $number, status: $status, statusLabel: $statusLabel, paymentMethod: $paymentMethod, paymentStatus: $paymentStatus, total: $total, currency: $currency, canCancel: $canCancel, canSubmitReceipt: $canSubmitReceipt, receiptValidationHours: $receiptValidationHours, bankDetails: $bankDetails, receipt: $receipt)';
}


}

/// @nodoc
abstract mixin class $PlacedOrderCopyWith<$Res>  {
  factory $PlacedOrderCopyWith(PlacedOrder value, $Res Function(PlacedOrder) _then) = _$PlacedOrderCopyWithImpl;
@useResult
$Res call({
 String id, String number, String status, String statusLabel, PaymentMethod paymentMethod, String paymentStatus, double total, String currency, bool canCancel, bool canSubmitReceipt, int receiptValidationHours, BankDetails? bankDetails, OrderReceipt? receipt
});


$BankDetailsCopyWith<$Res>? get bankDetails;$OrderReceiptCopyWith<$Res>? get receipt;

}
/// @nodoc
class _$PlacedOrderCopyWithImpl<$Res>
    implements $PlacedOrderCopyWith<$Res> {
  _$PlacedOrderCopyWithImpl(this._self, this._then);

  final PlacedOrder _self;
  final $Res Function(PlacedOrder) _then;

/// Create a copy of PlacedOrder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? status = null,Object? statusLabel = null,Object? paymentMethod = null,Object? paymentStatus = null,Object? total = null,Object? currency = null,Object? canCancel = null,Object? canSubmitReceipt = null,Object? receiptValidationHours = null,Object? bankDetails = freezed,Object? receipt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,statusLabel: null == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
as String,paymentMethod: null == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod,paymentStatus: null == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,canCancel: null == canCancel ? _self.canCancel : canCancel // ignore: cast_nullable_to_non_nullable
as bool,canSubmitReceipt: null == canSubmitReceipt ? _self.canSubmitReceipt : canSubmitReceipt // ignore: cast_nullable_to_non_nullable
as bool,receiptValidationHours: null == receiptValidationHours ? _self.receiptValidationHours : receiptValidationHours // ignore: cast_nullable_to_non_nullable
as int,bankDetails: freezed == bankDetails ? _self.bankDetails : bankDetails // ignore: cast_nullable_to_non_nullable
as BankDetails?,receipt: freezed == receipt ? _self.receipt : receipt // ignore: cast_nullable_to_non_nullable
as OrderReceipt?,
  ));
}
/// Create a copy of PlacedOrder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BankDetailsCopyWith<$Res>? get bankDetails {
    if (_self.bankDetails == null) {
    return null;
  }

  return $BankDetailsCopyWith<$Res>(_self.bankDetails!, (value) {
    return _then(_self.copyWith(bankDetails: value));
  });
}/// Create a copy of PlacedOrder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderReceiptCopyWith<$Res>? get receipt {
    if (_self.receipt == null) {
    return null;
  }

  return $OrderReceiptCopyWith<$Res>(_self.receipt!, (value) {
    return _then(_self.copyWith(receipt: value));
  });
}
}


/// Adds pattern-matching-related methods to [PlacedOrder].
extension PlacedOrderPatterns on PlacedOrder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlacedOrder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlacedOrder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlacedOrder value)  $default,){
final _that = this;
switch (_that) {
case _PlacedOrder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlacedOrder value)?  $default,){
final _that = this;
switch (_that) {
case _PlacedOrder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String number,  String status,  String statusLabel,  PaymentMethod paymentMethod,  String paymentStatus,  double total,  String currency,  bool canCancel,  bool canSubmitReceipt,  int receiptValidationHours,  BankDetails? bankDetails,  OrderReceipt? receipt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlacedOrder() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String number,  String status,  String statusLabel,  PaymentMethod paymentMethod,  String paymentStatus,  double total,  String currency,  bool canCancel,  bool canSubmitReceipt,  int receiptValidationHours,  BankDetails? bankDetails,  OrderReceipt? receipt)  $default,) {final _that = this;
switch (_that) {
case _PlacedOrder():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String number,  String status,  String statusLabel,  PaymentMethod paymentMethod,  String paymentStatus,  double total,  String currency,  bool canCancel,  bool canSubmitReceipt,  int receiptValidationHours,  BankDetails? bankDetails,  OrderReceipt? receipt)?  $default,) {final _that = this;
switch (_that) {
case _PlacedOrder() when $default != null:
return $default(_that.id,_that.number,_that.status,_that.statusLabel,_that.paymentMethod,_that.paymentStatus,_that.total,_that.currency,_that.canCancel,_that.canSubmitReceipt,_that.receiptValidationHours,_that.bankDetails,_that.receipt);case _:
  return null;

}
}

}

/// @nodoc


class _PlacedOrder extends PlacedOrder {
  const _PlacedOrder({required this.id, required this.number, required this.status, this.statusLabel = '', required this.paymentMethod, required this.paymentStatus, required this.total, this.currency = 'DZD', this.canCancel = false, this.canSubmitReceipt = false, this.receiptValidationHours = 24, this.bankDetails, this.receipt}): super._();
  

@override final  String id;
@override final  String number;
@override final  String status;
@override@JsonKey() final  String statusLabel;
@override final  PaymentMethod paymentMethod;
@override final  String paymentStatus;
@override final  double total;
@override@JsonKey() final  String currency;
@override@JsonKey() final  bool canCancel;
@override@JsonKey() final  bool canSubmitReceipt;
@override@JsonKey() final  int receiptValidationHours;
@override final  BankDetails? bankDetails;
@override final  OrderReceipt? receipt;

/// Create a copy of PlacedOrder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlacedOrderCopyWith<_PlacedOrder> get copyWith => __$PlacedOrderCopyWithImpl<_PlacedOrder>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlacedOrder&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusLabel, statusLabel) || other.statusLabel == statusLabel)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.total, total) || other.total == total)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.canCancel, canCancel) || other.canCancel == canCancel)&&(identical(other.canSubmitReceipt, canSubmitReceipt) || other.canSubmitReceipt == canSubmitReceipt)&&(identical(other.receiptValidationHours, receiptValidationHours) || other.receiptValidationHours == receiptValidationHours)&&(identical(other.bankDetails, bankDetails) || other.bankDetails == bankDetails)&&(identical(other.receipt, receipt) || other.receipt == receipt));
}


@override
int get hashCode => Object.hash(runtimeType,id,number,status,statusLabel,paymentMethod,paymentStatus,total,currency,canCancel,canSubmitReceipt,receiptValidationHours,bankDetails,receipt);

@override
String toString() {
  return 'PlacedOrder(id: $id, number: $number, status: $status, statusLabel: $statusLabel, paymentMethod: $paymentMethod, paymentStatus: $paymentStatus, total: $total, currency: $currency, canCancel: $canCancel, canSubmitReceipt: $canSubmitReceipt, receiptValidationHours: $receiptValidationHours, bankDetails: $bankDetails, receipt: $receipt)';
}


}

/// @nodoc
abstract mixin class _$PlacedOrderCopyWith<$Res> implements $PlacedOrderCopyWith<$Res> {
  factory _$PlacedOrderCopyWith(_PlacedOrder value, $Res Function(_PlacedOrder) _then) = __$PlacedOrderCopyWithImpl;
@override @useResult
$Res call({
 String id, String number, String status, String statusLabel, PaymentMethod paymentMethod, String paymentStatus, double total, String currency, bool canCancel, bool canSubmitReceipt, int receiptValidationHours, BankDetails? bankDetails, OrderReceipt? receipt
});


@override $BankDetailsCopyWith<$Res>? get bankDetails;@override $OrderReceiptCopyWith<$Res>? get receipt;

}
/// @nodoc
class __$PlacedOrderCopyWithImpl<$Res>
    implements _$PlacedOrderCopyWith<$Res> {
  __$PlacedOrderCopyWithImpl(this._self, this._then);

  final _PlacedOrder _self;
  final $Res Function(_PlacedOrder) _then;

/// Create a copy of PlacedOrder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? status = null,Object? statusLabel = null,Object? paymentMethod = null,Object? paymentStatus = null,Object? total = null,Object? currency = null,Object? canCancel = null,Object? canSubmitReceipt = null,Object? receiptValidationHours = null,Object? bankDetails = freezed,Object? receipt = freezed,}) {
  return _then(_PlacedOrder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,statusLabel: null == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
as String,paymentMethod: null == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod,paymentStatus: null == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,canCancel: null == canCancel ? _self.canCancel : canCancel // ignore: cast_nullable_to_non_nullable
as bool,canSubmitReceipt: null == canSubmitReceipt ? _self.canSubmitReceipt : canSubmitReceipt // ignore: cast_nullable_to_non_nullable
as bool,receiptValidationHours: null == receiptValidationHours ? _self.receiptValidationHours : receiptValidationHours // ignore: cast_nullable_to_non_nullable
as int,bankDetails: freezed == bankDetails ? _self.bankDetails : bankDetails // ignore: cast_nullable_to_non_nullable
as BankDetails?,receipt: freezed == receipt ? _self.receipt : receipt // ignore: cast_nullable_to_non_nullable
as OrderReceipt?,
  ));
}

/// Create a copy of PlacedOrder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BankDetailsCopyWith<$Res>? get bankDetails {
    if (_self.bankDetails == null) {
    return null;
  }

  return $BankDetailsCopyWith<$Res>(_self.bankDetails!, (value) {
    return _then(_self.copyWith(bankDetails: value));
  });
}/// Create a copy of PlacedOrder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderReceiptCopyWith<$Res>? get receipt {
    if (_self.receipt == null) {
    return null;
  }

  return $OrderReceiptCopyWith<$Res>(_self.receipt!, (value) {
    return _then(_self.copyWith(receipt: value));
  });
}
}

// dart format on
