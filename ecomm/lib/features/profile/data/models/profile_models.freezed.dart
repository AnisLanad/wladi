// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserPreferencesModel {

 String get language; bool get notifyPush; bool get notifyEmail; bool get notifySms;
/// Create a copy of UserPreferencesModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserPreferencesModelCopyWith<UserPreferencesModel> get copyWith => _$UserPreferencesModelCopyWithImpl<UserPreferencesModel>(this as UserPreferencesModel, _$identity);

  /// Serializes this UserPreferencesModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserPreferencesModel&&(identical(other.language, language) || other.language == language)&&(identical(other.notifyPush, notifyPush) || other.notifyPush == notifyPush)&&(identical(other.notifyEmail, notifyEmail) || other.notifyEmail == notifyEmail)&&(identical(other.notifySms, notifySms) || other.notifySms == notifySms));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,language,notifyPush,notifyEmail,notifySms);

@override
String toString() {
  return 'UserPreferencesModel(language: $language, notifyPush: $notifyPush, notifyEmail: $notifyEmail, notifySms: $notifySms)';
}


}

/// @nodoc
abstract mixin class $UserPreferencesModelCopyWith<$Res>  {
  factory $UserPreferencesModelCopyWith(UserPreferencesModel value, $Res Function(UserPreferencesModel) _then) = _$UserPreferencesModelCopyWithImpl;
@useResult
$Res call({
 String language, bool notifyPush, bool notifyEmail, bool notifySms
});




}
/// @nodoc
class _$UserPreferencesModelCopyWithImpl<$Res>
    implements $UserPreferencesModelCopyWith<$Res> {
  _$UserPreferencesModelCopyWithImpl(this._self, this._then);

  final UserPreferencesModel _self;
  final $Res Function(UserPreferencesModel) _then;

/// Create a copy of UserPreferencesModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? language = null,Object? notifyPush = null,Object? notifyEmail = null,Object? notifySms = null,}) {
  return _then(_self.copyWith(
language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,notifyPush: null == notifyPush ? _self.notifyPush : notifyPush // ignore: cast_nullable_to_non_nullable
as bool,notifyEmail: null == notifyEmail ? _self.notifyEmail : notifyEmail // ignore: cast_nullable_to_non_nullable
as bool,notifySms: null == notifySms ? _self.notifySms : notifySms // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [UserPreferencesModel].
extension UserPreferencesModelPatterns on UserPreferencesModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserPreferencesModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserPreferencesModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserPreferencesModel value)  $default,){
final _that = this;
switch (_that) {
case _UserPreferencesModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserPreferencesModel value)?  $default,){
final _that = this;
switch (_that) {
case _UserPreferencesModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String language,  bool notifyPush,  bool notifyEmail,  bool notifySms)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserPreferencesModel() when $default != null:
return $default(_that.language,_that.notifyPush,_that.notifyEmail,_that.notifySms);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String language,  bool notifyPush,  bool notifyEmail,  bool notifySms)  $default,) {final _that = this;
switch (_that) {
case _UserPreferencesModel():
return $default(_that.language,_that.notifyPush,_that.notifyEmail,_that.notifySms);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String language,  bool notifyPush,  bool notifyEmail,  bool notifySms)?  $default,) {final _that = this;
switch (_that) {
case _UserPreferencesModel() when $default != null:
return $default(_that.language,_that.notifyPush,_that.notifyEmail,_that.notifySms);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _UserPreferencesModel extends UserPreferencesModel {
  const _UserPreferencesModel({this.language = 'fr', this.notifyPush = true, this.notifyEmail = true, this.notifySms = false}): super._();
  factory _UserPreferencesModel.fromJson(Map<String, dynamic> json) => _$UserPreferencesModelFromJson(json);

@override@JsonKey() final  String language;
@override@JsonKey() final  bool notifyPush;
@override@JsonKey() final  bool notifyEmail;
@override@JsonKey() final  bool notifySms;

/// Create a copy of UserPreferencesModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserPreferencesModelCopyWith<_UserPreferencesModel> get copyWith => __$UserPreferencesModelCopyWithImpl<_UserPreferencesModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserPreferencesModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserPreferencesModel&&(identical(other.language, language) || other.language == language)&&(identical(other.notifyPush, notifyPush) || other.notifyPush == notifyPush)&&(identical(other.notifyEmail, notifyEmail) || other.notifyEmail == notifyEmail)&&(identical(other.notifySms, notifySms) || other.notifySms == notifySms));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,language,notifyPush,notifyEmail,notifySms);

@override
String toString() {
  return 'UserPreferencesModel(language: $language, notifyPush: $notifyPush, notifyEmail: $notifyEmail, notifySms: $notifySms)';
}


}

/// @nodoc
abstract mixin class _$UserPreferencesModelCopyWith<$Res> implements $UserPreferencesModelCopyWith<$Res> {
  factory _$UserPreferencesModelCopyWith(_UserPreferencesModel value, $Res Function(_UserPreferencesModel) _then) = __$UserPreferencesModelCopyWithImpl;
@override @useResult
$Res call({
 String language, bool notifyPush, bool notifyEmail, bool notifySms
});




}
/// @nodoc
class __$UserPreferencesModelCopyWithImpl<$Res>
    implements _$UserPreferencesModelCopyWith<$Res> {
  __$UserPreferencesModelCopyWithImpl(this._self, this._then);

  final _UserPreferencesModel _self;
  final $Res Function(_UserPreferencesModel) _then;

/// Create a copy of UserPreferencesModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? language = null,Object? notifyPush = null,Object? notifyEmail = null,Object? notifySms = null,}) {
  return _then(_UserPreferencesModel(
language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,notifyPush: null == notifyPush ? _self.notifyPush : notifyPush // ignore: cast_nullable_to_non_nullable
as bool,notifyEmail: null == notifyEmail ? _self.notifyEmail : notifyEmail // ignore: cast_nullable_to_non_nullable
as bool,notifySms: null == notifySms ? _self.notifySms : notifySms // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ProfileSummaryModel {

 int get orders; int get cart; int get favorites;
/// Create a copy of ProfileSummaryModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileSummaryModelCopyWith<ProfileSummaryModel> get copyWith => _$ProfileSummaryModelCopyWithImpl<ProfileSummaryModel>(this as ProfileSummaryModel, _$identity);

  /// Serializes this ProfileSummaryModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileSummaryModel&&(identical(other.orders, orders) || other.orders == orders)&&(identical(other.cart, cart) || other.cart == cart)&&(identical(other.favorites, favorites) || other.favorites == favorites));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,orders,cart,favorites);

@override
String toString() {
  return 'ProfileSummaryModel(orders: $orders, cart: $cart, favorites: $favorites)';
}


}

/// @nodoc
abstract mixin class $ProfileSummaryModelCopyWith<$Res>  {
  factory $ProfileSummaryModelCopyWith(ProfileSummaryModel value, $Res Function(ProfileSummaryModel) _then) = _$ProfileSummaryModelCopyWithImpl;
@useResult
$Res call({
 int orders, int cart, int favorites
});




}
/// @nodoc
class _$ProfileSummaryModelCopyWithImpl<$Res>
    implements $ProfileSummaryModelCopyWith<$Res> {
  _$ProfileSummaryModelCopyWithImpl(this._self, this._then);

  final ProfileSummaryModel _self;
  final $Res Function(ProfileSummaryModel) _then;

/// Create a copy of ProfileSummaryModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orders = null,Object? cart = null,Object? favorites = null,}) {
  return _then(_self.copyWith(
orders: null == orders ? _self.orders : orders // ignore: cast_nullable_to_non_nullable
as int,cart: null == cart ? _self.cart : cart // ignore: cast_nullable_to_non_nullable
as int,favorites: null == favorites ? _self.favorites : favorites // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ProfileSummaryModel].
extension ProfileSummaryModelPatterns on ProfileSummaryModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileSummaryModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileSummaryModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileSummaryModel value)  $default,){
final _that = this;
switch (_that) {
case _ProfileSummaryModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileSummaryModel value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileSummaryModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int orders,  int cart,  int favorites)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileSummaryModel() when $default != null:
return $default(_that.orders,_that.cart,_that.favorites);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int orders,  int cart,  int favorites)  $default,) {final _that = this;
switch (_that) {
case _ProfileSummaryModel():
return $default(_that.orders,_that.cart,_that.favorites);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int orders,  int cart,  int favorites)?  $default,) {final _that = this;
switch (_that) {
case _ProfileSummaryModel() when $default != null:
return $default(_that.orders,_that.cart,_that.favorites);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProfileSummaryModel extends ProfileSummaryModel {
  const _ProfileSummaryModel({this.orders = 0, this.cart = 0, this.favorites = 0}): super._();
  factory _ProfileSummaryModel.fromJson(Map<String, dynamic> json) => _$ProfileSummaryModelFromJson(json);

@override@JsonKey() final  int orders;
@override@JsonKey() final  int cart;
@override@JsonKey() final  int favorites;

/// Create a copy of ProfileSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileSummaryModelCopyWith<_ProfileSummaryModel> get copyWith => __$ProfileSummaryModelCopyWithImpl<_ProfileSummaryModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProfileSummaryModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileSummaryModel&&(identical(other.orders, orders) || other.orders == orders)&&(identical(other.cart, cart) || other.cart == cart)&&(identical(other.favorites, favorites) || other.favorites == favorites));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,orders,cart,favorites);

@override
String toString() {
  return 'ProfileSummaryModel(orders: $orders, cart: $cart, favorites: $favorites)';
}


}

/// @nodoc
abstract mixin class _$ProfileSummaryModelCopyWith<$Res> implements $ProfileSummaryModelCopyWith<$Res> {
  factory _$ProfileSummaryModelCopyWith(_ProfileSummaryModel value, $Res Function(_ProfileSummaryModel) _then) = __$ProfileSummaryModelCopyWithImpl;
@override @useResult
$Res call({
 int orders, int cart, int favorites
});




}
/// @nodoc
class __$ProfileSummaryModelCopyWithImpl<$Res>
    implements _$ProfileSummaryModelCopyWith<$Res> {
  __$ProfileSummaryModelCopyWithImpl(this._self, this._then);

  final _ProfileSummaryModel _self;
  final $Res Function(_ProfileSummaryModel) _then;

/// Create a copy of ProfileSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orders = null,Object? cart = null,Object? favorites = null,}) {
  return _then(_ProfileSummaryModel(
orders: null == orders ? _self.orders : orders // ignore: cast_nullable_to_non_nullable
as int,cart: null == cart ? _self.cart : cart // ignore: cast_nullable_to_non_nullable
as int,favorites: null == favorites ? _self.favorites : favorites // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ContentPageModel {

 String get slug; String get title; String get body; String? get updatedAt;
/// Create a copy of ContentPageModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContentPageModelCopyWith<ContentPageModel> get copyWith => _$ContentPageModelCopyWithImpl<ContentPageModel>(this as ContentPageModel, _$identity);

  /// Serializes this ContentPageModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContentPageModel&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,slug,title,body,updatedAt);

@override
String toString() {
  return 'ContentPageModel(slug: $slug, title: $title, body: $body, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $ContentPageModelCopyWith<$Res>  {
  factory $ContentPageModelCopyWith(ContentPageModel value, $Res Function(ContentPageModel) _then) = _$ContentPageModelCopyWithImpl;
@useResult
$Res call({
 String slug, String title, String body, String? updatedAt
});




}
/// @nodoc
class _$ContentPageModelCopyWithImpl<$Res>
    implements $ContentPageModelCopyWith<$Res> {
  _$ContentPageModelCopyWithImpl(this._self, this._then);

  final ContentPageModel _self;
  final $Res Function(ContentPageModel) _then;

/// Create a copy of ContentPageModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? slug = null,Object? title = null,Object? body = null,Object? updatedAt = freezed,}) {
  return _then(_self.copyWith(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ContentPageModel].
extension ContentPageModelPatterns on ContentPageModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContentPageModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContentPageModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContentPageModel value)  $default,){
final _that = this;
switch (_that) {
case _ContentPageModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContentPageModel value)?  $default,){
final _that = this;
switch (_that) {
case _ContentPageModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String slug,  String title,  String body,  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContentPageModel() when $default != null:
return $default(_that.slug,_that.title,_that.body,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String slug,  String title,  String body,  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _ContentPageModel():
return $default(_that.slug,_that.title,_that.body,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String slug,  String title,  String body,  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _ContentPageModel() when $default != null:
return $default(_that.slug,_that.title,_that.body,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _ContentPageModel extends ContentPageModel {
  const _ContentPageModel({required this.slug, required this.title, this.body = '', this.updatedAt}): super._();
  factory _ContentPageModel.fromJson(Map<String, dynamic> json) => _$ContentPageModelFromJson(json);

@override final  String slug;
@override final  String title;
@override@JsonKey() final  String body;
@override final  String? updatedAt;

/// Create a copy of ContentPageModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContentPageModelCopyWith<_ContentPageModel> get copyWith => __$ContentPageModelCopyWithImpl<_ContentPageModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContentPageModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContentPageModel&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,slug,title,body,updatedAt);

@override
String toString() {
  return 'ContentPageModel(slug: $slug, title: $title, body: $body, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ContentPageModelCopyWith<$Res> implements $ContentPageModelCopyWith<$Res> {
  factory _$ContentPageModelCopyWith(_ContentPageModel value, $Res Function(_ContentPageModel) _then) = __$ContentPageModelCopyWithImpl;
@override @useResult
$Res call({
 String slug, String title, String body, String? updatedAt
});




}
/// @nodoc
class __$ContentPageModelCopyWithImpl<$Res>
    implements _$ContentPageModelCopyWith<$Res> {
  __$ContentPageModelCopyWithImpl(this._self, this._then);

  final _ContentPageModel _self;
  final $Res Function(_ContentPageModel) _then;

/// Create a copy of ContentPageModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? slug = null,Object? title = null,Object? body = null,Object? updatedAt = freezed,}) {
  return _then(_ContentPageModel(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
