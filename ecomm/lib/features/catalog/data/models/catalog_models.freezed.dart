// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CategoryModel {

 int get id; String get name; String get slug; String? get image; CategoryModel? get parent; List<CategoryModel> get children;
/// Create a copy of CategoryModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryModelCopyWith<CategoryModel> get copyWith => _$CategoryModelCopyWithImpl<CategoryModel>(this as CategoryModel, _$identity);

  /// Serializes this CategoryModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategoryModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.image, image) || other.image == image)&&(identical(other.parent, parent) || other.parent == parent)&&const DeepCollectionEquality().equals(other.children, children));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,image,parent,const DeepCollectionEquality().hash(children));

@override
String toString() {
  return 'CategoryModel(id: $id, name: $name, slug: $slug, image: $image, parent: $parent, children: $children)';
}


}

/// @nodoc
abstract mixin class $CategoryModelCopyWith<$Res>  {
  factory $CategoryModelCopyWith(CategoryModel value, $Res Function(CategoryModel) _then) = _$CategoryModelCopyWithImpl;
@useResult
$Res call({
 int id, String name, String slug, String? image, CategoryModel? parent, List<CategoryModel> children
});


$CategoryModelCopyWith<$Res>? get parent;

}
/// @nodoc
class _$CategoryModelCopyWithImpl<$Res>
    implements $CategoryModelCopyWith<$Res> {
  _$CategoryModelCopyWithImpl(this._self, this._then);

  final CategoryModel _self;
  final $Res Function(CategoryModel) _then;

/// Create a copy of CategoryModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? image = freezed,Object? parent = freezed,Object? children = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,parent: freezed == parent ? _self.parent : parent // ignore: cast_nullable_to_non_nullable
as CategoryModel?,children: null == children ? _self.children : children // ignore: cast_nullable_to_non_nullable
as List<CategoryModel>,
  ));
}
/// Create a copy of CategoryModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryModelCopyWith<$Res>? get parent {
    if (_self.parent == null) {
    return null;
  }

  return $CategoryModelCopyWith<$Res>(_self.parent!, (value) {
    return _then(_self.copyWith(parent: value));
  });
}
}


/// Adds pattern-matching-related methods to [CategoryModel].
extension CategoryModelPatterns on CategoryModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CategoryModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CategoryModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CategoryModel value)  $default,){
final _that = this;
switch (_that) {
case _CategoryModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CategoryModel value)?  $default,){
final _that = this;
switch (_that) {
case _CategoryModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String slug,  String? image,  CategoryModel? parent,  List<CategoryModel> children)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CategoryModel() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.image,_that.parent,_that.children);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String slug,  String? image,  CategoryModel? parent,  List<CategoryModel> children)  $default,) {final _that = this;
switch (_that) {
case _CategoryModel():
return $default(_that.id,_that.name,_that.slug,_that.image,_that.parent,_that.children);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String slug,  String? image,  CategoryModel? parent,  List<CategoryModel> children)?  $default,) {final _that = this;
switch (_that) {
case _CategoryModel() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.image,_that.parent,_that.children);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _CategoryModel extends CategoryModel {
  const _CategoryModel({required this.id, required this.name, required this.slug, this.image, this.parent, final  List<CategoryModel> children = const <CategoryModel>[]}): _children = children,super._();
  factory _CategoryModel.fromJson(Map<String, dynamic> json) => _$CategoryModelFromJson(json);

@override final  int id;
@override final  String name;
@override final  String slug;
@override final  String? image;
@override final  CategoryModel? parent;
 final  List<CategoryModel> _children;
@override@JsonKey() List<CategoryModel> get children {
  if (_children is EqualUnmodifiableListView) return _children;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_children);
}


/// Create a copy of CategoryModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategoryModelCopyWith<_CategoryModel> get copyWith => __$CategoryModelCopyWithImpl<_CategoryModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CategoryModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CategoryModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.image, image) || other.image == image)&&(identical(other.parent, parent) || other.parent == parent)&&const DeepCollectionEquality().equals(other._children, _children));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,image,parent,const DeepCollectionEquality().hash(_children));

@override
String toString() {
  return 'CategoryModel(id: $id, name: $name, slug: $slug, image: $image, parent: $parent, children: $children)';
}


}

/// @nodoc
abstract mixin class _$CategoryModelCopyWith<$Res> implements $CategoryModelCopyWith<$Res> {
  factory _$CategoryModelCopyWith(_CategoryModel value, $Res Function(_CategoryModel) _then) = __$CategoryModelCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String slug, String? image, CategoryModel? parent, List<CategoryModel> children
});


@override $CategoryModelCopyWith<$Res>? get parent;

}
/// @nodoc
class __$CategoryModelCopyWithImpl<$Res>
    implements _$CategoryModelCopyWith<$Res> {
  __$CategoryModelCopyWithImpl(this._self, this._then);

  final _CategoryModel _self;
  final $Res Function(_CategoryModel) _then;

/// Create a copy of CategoryModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? image = freezed,Object? parent = freezed,Object? children = null,}) {
  return _then(_CategoryModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,parent: freezed == parent ? _self.parent : parent // ignore: cast_nullable_to_non_nullable
as CategoryModel?,children: null == children ? _self._children : children // ignore: cast_nullable_to_non_nullable
as List<CategoryModel>,
  ));
}

/// Create a copy of CategoryModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryModelCopyWith<$Res>? get parent {
    if (_self.parent == null) {
    return null;
  }

  return $CategoryModelCopyWith<$Res>(_self.parent!, (value) {
    return _then(_self.copyWith(parent: value));
  });
}
}


/// @nodoc
mixin _$BrandModel {

 int get id; String get name; String get slug; String? get logo;
/// Create a copy of BrandModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrandModelCopyWith<BrandModel> get copyWith => _$BrandModelCopyWithImpl<BrandModel>(this as BrandModel, _$identity);

  /// Serializes this BrandModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrandModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.logo, logo) || other.logo == logo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,logo);

@override
String toString() {
  return 'BrandModel(id: $id, name: $name, slug: $slug, logo: $logo)';
}


}

/// @nodoc
abstract mixin class $BrandModelCopyWith<$Res>  {
  factory $BrandModelCopyWith(BrandModel value, $Res Function(BrandModel) _then) = _$BrandModelCopyWithImpl;
@useResult
$Res call({
 int id, String name, String slug, String? logo
});




}
/// @nodoc
class _$BrandModelCopyWithImpl<$Res>
    implements $BrandModelCopyWith<$Res> {
  _$BrandModelCopyWithImpl(this._self, this._then);

  final BrandModel _self;
  final $Res Function(BrandModel) _then;

/// Create a copy of BrandModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? logo = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BrandModel].
extension BrandModelPatterns on BrandModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BrandModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BrandModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BrandModel value)  $default,){
final _that = this;
switch (_that) {
case _BrandModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BrandModel value)?  $default,){
final _that = this;
switch (_that) {
case _BrandModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String slug,  String? logo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BrandModel() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.logo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String slug,  String? logo)  $default,) {final _that = this;
switch (_that) {
case _BrandModel():
return $default(_that.id,_that.name,_that.slug,_that.logo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String slug,  String? logo)?  $default,) {final _that = this;
switch (_that) {
case _BrandModel() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.logo);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _BrandModel extends BrandModel {
  const _BrandModel({required this.id, required this.name, required this.slug, this.logo}): super._();
  factory _BrandModel.fromJson(Map<String, dynamic> json) => _$BrandModelFromJson(json);

@override final  int id;
@override final  String name;
@override final  String slug;
@override final  String? logo;

/// Create a copy of BrandModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BrandModelCopyWith<_BrandModel> get copyWith => __$BrandModelCopyWithImpl<_BrandModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BrandModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BrandModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.logo, logo) || other.logo == logo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,slug,logo);

@override
String toString() {
  return 'BrandModel(id: $id, name: $name, slug: $slug, logo: $logo)';
}


}

/// @nodoc
abstract mixin class _$BrandModelCopyWith<$Res> implements $BrandModelCopyWith<$Res> {
  factory _$BrandModelCopyWith(_BrandModel value, $Res Function(_BrandModel) _then) = __$BrandModelCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String slug, String? logo
});




}
/// @nodoc
class __$BrandModelCopyWithImpl<$Res>
    implements _$BrandModelCopyWith<$Res> {
  __$BrandModelCopyWithImpl(this._self, this._then);

  final _BrandModel _self;
  final $Res Function(_BrandModel) _then;

/// Create a copy of BrandModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? logo = freezed,}) {
  return _then(_BrandModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,logo: freezed == logo ? _self.logo : logo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ColorModel {

 String get name; String get hex;
/// Create a copy of ColorModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ColorModelCopyWith<ColorModel> get copyWith => _$ColorModelCopyWithImpl<ColorModel>(this as ColorModel, _$identity);

  /// Serializes this ColorModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ColorModel&&(identical(other.name, name) || other.name == name)&&(identical(other.hex, hex) || other.hex == hex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,hex);

@override
String toString() {
  return 'ColorModel(name: $name, hex: $hex)';
}


}

/// @nodoc
abstract mixin class $ColorModelCopyWith<$Res>  {
  factory $ColorModelCopyWith(ColorModel value, $Res Function(ColorModel) _then) = _$ColorModelCopyWithImpl;
@useResult
$Res call({
 String name, String hex
});




}
/// @nodoc
class _$ColorModelCopyWithImpl<$Res>
    implements $ColorModelCopyWith<$Res> {
  _$ColorModelCopyWithImpl(this._self, this._then);

  final ColorModel _self;
  final $Res Function(ColorModel) _then;

/// Create a copy of ColorModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? hex = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,hex: null == hex ? _self.hex : hex // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ColorModel].
extension ColorModelPatterns on ColorModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ColorModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ColorModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ColorModel value)  $default,){
final _that = this;
switch (_that) {
case _ColorModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ColorModel value)?  $default,){
final _that = this;
switch (_that) {
case _ColorModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String hex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ColorModel() when $default != null:
return $default(_that.name,_that.hex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String hex)  $default,) {final _that = this;
switch (_that) {
case _ColorModel():
return $default(_that.name,_that.hex);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String hex)?  $default,) {final _that = this;
switch (_that) {
case _ColorModel() when $default != null:
return $default(_that.name,_that.hex);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ColorModel extends ColorModel {
  const _ColorModel({required this.name, this.hex = ''}): super._();
  factory _ColorModel.fromJson(Map<String, dynamic> json) => _$ColorModelFromJson(json);

@override final  String name;
@override@JsonKey() final  String hex;

/// Create a copy of ColorModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ColorModelCopyWith<_ColorModel> get copyWith => __$ColorModelCopyWithImpl<_ColorModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ColorModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ColorModel&&(identical(other.name, name) || other.name == name)&&(identical(other.hex, hex) || other.hex == hex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,hex);

@override
String toString() {
  return 'ColorModel(name: $name, hex: $hex)';
}


}

/// @nodoc
abstract mixin class _$ColorModelCopyWith<$Res> implements $ColorModelCopyWith<$Res> {
  factory _$ColorModelCopyWith(_ColorModel value, $Res Function(_ColorModel) _then) = __$ColorModelCopyWithImpl;
@override @useResult
$Res call({
 String name, String hex
});




}
/// @nodoc
class __$ColorModelCopyWithImpl<$Res>
    implements _$ColorModelCopyWith<$Res> {
  __$ColorModelCopyWithImpl(this._self, this._then);

  final _ColorModel _self;
  final $Res Function(_ColorModel) _then;

/// Create a copy of ColorModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? hex = null,}) {
  return _then(_ColorModel(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,hex: null == hex ? _self.hex : hex // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ProductCardModel {

 String get id; String get slug; String get name; CategoryModel? get category; BrandModel? get brand;@JsonKey(fromJson: _money) double get price;@JsonKey(fromJson: _moneyOrNull) double? get compareAtPrice; int get discountPercent; String? get image; String? get thumbnail;@JsonKey(fromJson: _money) double get ratingAvg; int get ratingCount; int get soldCount; String get stockStatus; bool get isFavorite;
/// Create a copy of ProductCardModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductCardModelCopyWith<ProductCardModel> get copyWith => _$ProductCardModelCopyWithImpl<ProductCardModel>(this as ProductCardModel, _$identity);

  /// Serializes this ProductCardModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductCardModel&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.brand, brand) || other.brand == brand)&&(identical(other.price, price) || other.price == price)&&(identical(other.compareAtPrice, compareAtPrice) || other.compareAtPrice == compareAtPrice)&&(identical(other.discountPercent, discountPercent) || other.discountPercent == discountPercent)&&(identical(other.image, image) || other.image == image)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&(identical(other.ratingAvg, ratingAvg) || other.ratingAvg == ratingAvg)&&(identical(other.ratingCount, ratingCount) || other.ratingCount == ratingCount)&&(identical(other.soldCount, soldCount) || other.soldCount == soldCount)&&(identical(other.stockStatus, stockStatus) || other.stockStatus == stockStatus)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,name,category,brand,price,compareAtPrice,discountPercent,image,thumbnail,ratingAvg,ratingCount,soldCount,stockStatus,isFavorite);

@override
String toString() {
  return 'ProductCardModel(id: $id, slug: $slug, name: $name, category: $category, brand: $brand, price: $price, compareAtPrice: $compareAtPrice, discountPercent: $discountPercent, image: $image, thumbnail: $thumbnail, ratingAvg: $ratingAvg, ratingCount: $ratingCount, soldCount: $soldCount, stockStatus: $stockStatus, isFavorite: $isFavorite)';
}


}

/// @nodoc
abstract mixin class $ProductCardModelCopyWith<$Res>  {
  factory $ProductCardModelCopyWith(ProductCardModel value, $Res Function(ProductCardModel) _then) = _$ProductCardModelCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String name, CategoryModel? category, BrandModel? brand,@JsonKey(fromJson: _money) double price,@JsonKey(fromJson: _moneyOrNull) double? compareAtPrice, int discountPercent, String? image, String? thumbnail,@JsonKey(fromJson: _money) double ratingAvg, int ratingCount, int soldCount, String stockStatus, bool isFavorite
});


$CategoryModelCopyWith<$Res>? get category;$BrandModelCopyWith<$Res>? get brand;

}
/// @nodoc
class _$ProductCardModelCopyWithImpl<$Res>
    implements $ProductCardModelCopyWith<$Res> {
  _$ProductCardModelCopyWithImpl(this._self, this._then);

  final ProductCardModel _self;
  final $Res Function(ProductCardModel) _then;

/// Create a copy of ProductCardModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? category = freezed,Object? brand = freezed,Object? price = null,Object? compareAtPrice = freezed,Object? discountPercent = null,Object? image = freezed,Object? thumbnail = freezed,Object? ratingAvg = null,Object? ratingCount = null,Object? soldCount = null,Object? stockStatus = null,Object? isFavorite = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as CategoryModel?,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as BrandModel?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,compareAtPrice: freezed == compareAtPrice ? _self.compareAtPrice : compareAtPrice // ignore: cast_nullable_to_non_nullable
as double?,discountPercent: null == discountPercent ? _self.discountPercent : discountPercent // ignore: cast_nullable_to_non_nullable
as int,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,ratingCount: null == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int,soldCount: null == soldCount ? _self.soldCount : soldCount // ignore: cast_nullable_to_non_nullable
as int,stockStatus: null == stockStatus ? _self.stockStatus : stockStatus // ignore: cast_nullable_to_non_nullable
as String,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ProductCardModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryModelCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $CategoryModelCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}/// Create a copy of ProductCardModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BrandModelCopyWith<$Res>? get brand {
    if (_self.brand == null) {
    return null;
  }

  return $BrandModelCopyWith<$Res>(_self.brand!, (value) {
    return _then(_self.copyWith(brand: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProductCardModel].
extension ProductCardModelPatterns on ProductCardModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductCardModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductCardModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductCardModel value)  $default,){
final _that = this;
switch (_that) {
case _ProductCardModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductCardModel value)?  $default,){
final _that = this;
switch (_that) {
case _ProductCardModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  CategoryModel? category,  BrandModel? brand, @JsonKey(fromJson: _money)  double price, @JsonKey(fromJson: _moneyOrNull)  double? compareAtPrice,  int discountPercent,  String? image,  String? thumbnail, @JsonKey(fromJson: _money)  double ratingAvg,  int ratingCount,  int soldCount,  String stockStatus,  bool isFavorite)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductCardModel() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.category,_that.brand,_that.price,_that.compareAtPrice,_that.discountPercent,_that.image,_that.thumbnail,_that.ratingAvg,_that.ratingCount,_that.soldCount,_that.stockStatus,_that.isFavorite);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  CategoryModel? category,  BrandModel? brand, @JsonKey(fromJson: _money)  double price, @JsonKey(fromJson: _moneyOrNull)  double? compareAtPrice,  int discountPercent,  String? image,  String? thumbnail, @JsonKey(fromJson: _money)  double ratingAvg,  int ratingCount,  int soldCount,  String stockStatus,  bool isFavorite)  $default,) {final _that = this;
switch (_that) {
case _ProductCardModel():
return $default(_that.id,_that.slug,_that.name,_that.category,_that.brand,_that.price,_that.compareAtPrice,_that.discountPercent,_that.image,_that.thumbnail,_that.ratingAvg,_that.ratingCount,_that.soldCount,_that.stockStatus,_that.isFavorite);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String name,  CategoryModel? category,  BrandModel? brand, @JsonKey(fromJson: _money)  double price, @JsonKey(fromJson: _moneyOrNull)  double? compareAtPrice,  int discountPercent,  String? image,  String? thumbnail, @JsonKey(fromJson: _money)  double ratingAvg,  int ratingCount,  int soldCount,  String stockStatus,  bool isFavorite)?  $default,) {final _that = this;
switch (_that) {
case _ProductCardModel() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.category,_that.brand,_that.price,_that.compareAtPrice,_that.discountPercent,_that.image,_that.thumbnail,_that.ratingAvg,_that.ratingCount,_that.soldCount,_that.stockStatus,_that.isFavorite);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _ProductCardModel extends ProductCardModel {
  const _ProductCardModel({required this.id, required this.slug, required this.name, this.category, this.brand, @JsonKey(fromJson: _money) required this.price, @JsonKey(fromJson: _moneyOrNull) this.compareAtPrice, this.discountPercent = 0, this.image, this.thumbnail, @JsonKey(fromJson: _money) this.ratingAvg = 0, this.ratingCount = 0, this.soldCount = 0, this.stockStatus = 'in_stock', this.isFavorite = false}): super._();
  factory _ProductCardModel.fromJson(Map<String, dynamic> json) => _$ProductCardModelFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String name;
@override final  CategoryModel? category;
@override final  BrandModel? brand;
@override@JsonKey(fromJson: _money) final  double price;
@override@JsonKey(fromJson: _moneyOrNull) final  double? compareAtPrice;
@override@JsonKey() final  int discountPercent;
@override final  String? image;
@override final  String? thumbnail;
@override@JsonKey(fromJson: _money) final  double ratingAvg;
@override@JsonKey() final  int ratingCount;
@override@JsonKey() final  int soldCount;
@override@JsonKey() final  String stockStatus;
@override@JsonKey() final  bool isFavorite;

/// Create a copy of ProductCardModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductCardModelCopyWith<_ProductCardModel> get copyWith => __$ProductCardModelCopyWithImpl<_ProductCardModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductCardModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductCardModel&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.brand, brand) || other.brand == brand)&&(identical(other.price, price) || other.price == price)&&(identical(other.compareAtPrice, compareAtPrice) || other.compareAtPrice == compareAtPrice)&&(identical(other.discountPercent, discountPercent) || other.discountPercent == discountPercent)&&(identical(other.image, image) || other.image == image)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&(identical(other.ratingAvg, ratingAvg) || other.ratingAvg == ratingAvg)&&(identical(other.ratingCount, ratingCount) || other.ratingCount == ratingCount)&&(identical(other.soldCount, soldCount) || other.soldCount == soldCount)&&(identical(other.stockStatus, stockStatus) || other.stockStatus == stockStatus)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,slug,name,category,brand,price,compareAtPrice,discountPercent,image,thumbnail,ratingAvg,ratingCount,soldCount,stockStatus,isFavorite);

@override
String toString() {
  return 'ProductCardModel(id: $id, slug: $slug, name: $name, category: $category, brand: $brand, price: $price, compareAtPrice: $compareAtPrice, discountPercent: $discountPercent, image: $image, thumbnail: $thumbnail, ratingAvg: $ratingAvg, ratingCount: $ratingCount, soldCount: $soldCount, stockStatus: $stockStatus, isFavorite: $isFavorite)';
}


}

/// @nodoc
abstract mixin class _$ProductCardModelCopyWith<$Res> implements $ProductCardModelCopyWith<$Res> {
  factory _$ProductCardModelCopyWith(_ProductCardModel value, $Res Function(_ProductCardModel) _then) = __$ProductCardModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String name, CategoryModel? category, BrandModel? brand,@JsonKey(fromJson: _money) double price,@JsonKey(fromJson: _moneyOrNull) double? compareAtPrice, int discountPercent, String? image, String? thumbnail,@JsonKey(fromJson: _money) double ratingAvg, int ratingCount, int soldCount, String stockStatus, bool isFavorite
});


@override $CategoryModelCopyWith<$Res>? get category;@override $BrandModelCopyWith<$Res>? get brand;

}
/// @nodoc
class __$ProductCardModelCopyWithImpl<$Res>
    implements _$ProductCardModelCopyWith<$Res> {
  __$ProductCardModelCopyWithImpl(this._self, this._then);

  final _ProductCardModel _self;
  final $Res Function(_ProductCardModel) _then;

/// Create a copy of ProductCardModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? category = freezed,Object? brand = freezed,Object? price = null,Object? compareAtPrice = freezed,Object? discountPercent = null,Object? image = freezed,Object? thumbnail = freezed,Object? ratingAvg = null,Object? ratingCount = null,Object? soldCount = null,Object? stockStatus = null,Object? isFavorite = null,}) {
  return _then(_ProductCardModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as CategoryModel?,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as BrandModel?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,compareAtPrice: freezed == compareAtPrice ? _self.compareAtPrice : compareAtPrice // ignore: cast_nullable_to_non_nullable
as double?,discountPercent: null == discountPercent ? _self.discountPercent : discountPercent // ignore: cast_nullable_to_non_nullable
as int,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,ratingCount: null == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int,soldCount: null == soldCount ? _self.soldCount : soldCount // ignore: cast_nullable_to_non_nullable
as int,stockStatus: null == stockStatus ? _self.stockStatus : stockStatus // ignore: cast_nullable_to_non_nullable
as String,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ProductCardModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryModelCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $CategoryModelCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}/// Create a copy of ProductCardModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BrandModelCopyWith<$Res>? get brand {
    if (_self.brand == null) {
    return null;
  }

  return $BrandModelCopyWith<$Res>(_self.brand!, (value) {
    return _then(_self.copyWith(brand: value));
  });
}
}


/// @nodoc
mixin _$ProductImageModel {

 String get image; String? get thumbnail; int get position;
/// Create a copy of ProductImageModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductImageModelCopyWith<ProductImageModel> get copyWith => _$ProductImageModelCopyWithImpl<ProductImageModel>(this as ProductImageModel, _$identity);

  /// Serializes this ProductImageModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductImageModel&&(identical(other.image, image) || other.image == image)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&(identical(other.position, position) || other.position == position));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,image,thumbnail,position);

@override
String toString() {
  return 'ProductImageModel(image: $image, thumbnail: $thumbnail, position: $position)';
}


}

/// @nodoc
abstract mixin class $ProductImageModelCopyWith<$Res>  {
  factory $ProductImageModelCopyWith(ProductImageModel value, $Res Function(ProductImageModel) _then) = _$ProductImageModelCopyWithImpl;
@useResult
$Res call({
 String image, String? thumbnail, int position
});




}
/// @nodoc
class _$ProductImageModelCopyWithImpl<$Res>
    implements $ProductImageModelCopyWith<$Res> {
  _$ProductImageModelCopyWithImpl(this._self, this._then);

  final ProductImageModel _self;
  final $Res Function(ProductImageModel) _then;

/// Create a copy of ProductImageModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? image = null,Object? thumbnail = freezed,Object? position = null,}) {
  return _then(_self.copyWith(
image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductImageModel].
extension ProductImageModelPatterns on ProductImageModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductImageModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductImageModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductImageModel value)  $default,){
final _that = this;
switch (_that) {
case _ProductImageModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductImageModel value)?  $default,){
final _that = this;
switch (_that) {
case _ProductImageModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String image,  String? thumbnail,  int position)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductImageModel() when $default != null:
return $default(_that.image,_that.thumbnail,_that.position);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String image,  String? thumbnail,  int position)  $default,) {final _that = this;
switch (_that) {
case _ProductImageModel():
return $default(_that.image,_that.thumbnail,_that.position);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String image,  String? thumbnail,  int position)?  $default,) {final _that = this;
switch (_that) {
case _ProductImageModel() when $default != null:
return $default(_that.image,_that.thumbnail,_that.position);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductImageModel implements ProductImageModel {
  const _ProductImageModel({required this.image, this.thumbnail, this.position = 0});
  factory _ProductImageModel.fromJson(Map<String, dynamic> json) => _$ProductImageModelFromJson(json);

@override final  String image;
@override final  String? thumbnail;
@override@JsonKey() final  int position;

/// Create a copy of ProductImageModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductImageModelCopyWith<_ProductImageModel> get copyWith => __$ProductImageModelCopyWithImpl<_ProductImageModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductImageModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductImageModel&&(identical(other.image, image) || other.image == image)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&(identical(other.position, position) || other.position == position));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,image,thumbnail,position);

@override
String toString() {
  return 'ProductImageModel(image: $image, thumbnail: $thumbnail, position: $position)';
}


}

/// @nodoc
abstract mixin class _$ProductImageModelCopyWith<$Res> implements $ProductImageModelCopyWith<$Res> {
  factory _$ProductImageModelCopyWith(_ProductImageModel value, $Res Function(_ProductImageModel) _then) = __$ProductImageModelCopyWithImpl;
@override @useResult
$Res call({
 String image, String? thumbnail, int position
});




}
/// @nodoc
class __$ProductImageModelCopyWithImpl<$Res>
    implements _$ProductImageModelCopyWith<$Res> {
  __$ProductImageModelCopyWithImpl(this._self, this._then);

  final _ProductImageModel _self;
  final $Res Function(_ProductImageModel) _then;

/// Create a copy of ProductImageModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? image = null,Object? thumbnail = freezed,Object? position = null,}) {
  return _then(_ProductImageModel(
image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ProductAttributeModel {

 String get name; String get value; int get position;
/// Create a copy of ProductAttributeModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductAttributeModelCopyWith<ProductAttributeModel> get copyWith => _$ProductAttributeModelCopyWithImpl<ProductAttributeModel>(this as ProductAttributeModel, _$identity);

  /// Serializes this ProductAttributeModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductAttributeModel&&(identical(other.name, name) || other.name == name)&&(identical(other.value, value) || other.value == value)&&(identical(other.position, position) || other.position == position));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,value,position);

@override
String toString() {
  return 'ProductAttributeModel(name: $name, value: $value, position: $position)';
}


}

/// @nodoc
abstract mixin class $ProductAttributeModelCopyWith<$Res>  {
  factory $ProductAttributeModelCopyWith(ProductAttributeModel value, $Res Function(ProductAttributeModel) _then) = _$ProductAttributeModelCopyWithImpl;
@useResult
$Res call({
 String name, String value, int position
});




}
/// @nodoc
class _$ProductAttributeModelCopyWithImpl<$Res>
    implements $ProductAttributeModelCopyWith<$Res> {
  _$ProductAttributeModelCopyWithImpl(this._self, this._then);

  final ProductAttributeModel _self;
  final $Res Function(ProductAttributeModel) _then;

/// Create a copy of ProductAttributeModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? value = null,Object? position = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductAttributeModel].
extension ProductAttributeModelPatterns on ProductAttributeModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductAttributeModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductAttributeModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductAttributeModel value)  $default,){
final _that = this;
switch (_that) {
case _ProductAttributeModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductAttributeModel value)?  $default,){
final _that = this;
switch (_that) {
case _ProductAttributeModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String value,  int position)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductAttributeModel() when $default != null:
return $default(_that.name,_that.value,_that.position);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String value,  int position)  $default,) {final _that = this;
switch (_that) {
case _ProductAttributeModel():
return $default(_that.name,_that.value,_that.position);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String value,  int position)?  $default,) {final _that = this;
switch (_that) {
case _ProductAttributeModel() when $default != null:
return $default(_that.name,_that.value,_that.position);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductAttributeModel implements ProductAttributeModel {
  const _ProductAttributeModel({required this.name, this.value = '', this.position = 0});
  factory _ProductAttributeModel.fromJson(Map<String, dynamic> json) => _$ProductAttributeModelFromJson(json);

@override final  String name;
@override@JsonKey() final  String value;
@override@JsonKey() final  int position;

/// Create a copy of ProductAttributeModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductAttributeModelCopyWith<_ProductAttributeModel> get copyWith => __$ProductAttributeModelCopyWithImpl<_ProductAttributeModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductAttributeModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductAttributeModel&&(identical(other.name, name) || other.name == name)&&(identical(other.value, value) || other.value == value)&&(identical(other.position, position) || other.position == position));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,value,position);

@override
String toString() {
  return 'ProductAttributeModel(name: $name, value: $value, position: $position)';
}


}

/// @nodoc
abstract mixin class _$ProductAttributeModelCopyWith<$Res> implements $ProductAttributeModelCopyWith<$Res> {
  factory _$ProductAttributeModelCopyWith(_ProductAttributeModel value, $Res Function(_ProductAttributeModel) _then) = __$ProductAttributeModelCopyWithImpl;
@override @useResult
$Res call({
 String name, String value, int position
});




}
/// @nodoc
class __$ProductAttributeModelCopyWithImpl<$Res>
    implements _$ProductAttributeModelCopyWith<$Res> {
  __$ProductAttributeModelCopyWithImpl(this._self, this._then);

  final _ProductAttributeModel _self;
  final $Res Function(_ProductAttributeModel) _then;

/// Create a copy of ProductAttributeModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? value = null,Object? position = null,}) {
  return _then(_ProductAttributeModel(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ProductVariantModel {

 int get id; Map<String, dynamic> get options; String get sku;@JsonKey(fromJson: _money) double get effectivePrice; int get stock;
/// Create a copy of ProductVariantModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductVariantModelCopyWith<ProductVariantModel> get copyWith => _$ProductVariantModelCopyWithImpl<ProductVariantModel>(this as ProductVariantModel, _$identity);

  /// Serializes this ProductVariantModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductVariantModel&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other.options, options)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.effectivePrice, effectivePrice) || other.effectivePrice == effectivePrice)&&(identical(other.stock, stock) || other.stock == stock));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,const DeepCollectionEquality().hash(options),sku,effectivePrice,stock);

@override
String toString() {
  return 'ProductVariantModel(id: $id, options: $options, sku: $sku, effectivePrice: $effectivePrice, stock: $stock)';
}


}

/// @nodoc
abstract mixin class $ProductVariantModelCopyWith<$Res>  {
  factory $ProductVariantModelCopyWith(ProductVariantModel value, $Res Function(ProductVariantModel) _then) = _$ProductVariantModelCopyWithImpl;
@useResult
$Res call({
 int id, Map<String, dynamic> options, String sku,@JsonKey(fromJson: _money) double effectivePrice, int stock
});




}
/// @nodoc
class _$ProductVariantModelCopyWithImpl<$Res>
    implements $ProductVariantModelCopyWith<$Res> {
  _$ProductVariantModelCopyWithImpl(this._self, this._then);

  final ProductVariantModel _self;
  final $Res Function(ProductVariantModel) _then;

/// Create a copy of ProductVariantModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? options = null,Object? sku = null,Object? effectivePrice = null,Object? stock = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,effectivePrice: null == effectivePrice ? _self.effectivePrice : effectivePrice // ignore: cast_nullable_to_non_nullable
as double,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductVariantModel].
extension ProductVariantModelPatterns on ProductVariantModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductVariantModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductVariantModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductVariantModel value)  $default,){
final _that = this;
switch (_that) {
case _ProductVariantModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductVariantModel value)?  $default,){
final _that = this;
switch (_that) {
case _ProductVariantModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  Map<String, dynamic> options,  String sku, @JsonKey(fromJson: _money)  double effectivePrice,  int stock)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductVariantModel() when $default != null:
return $default(_that.id,_that.options,_that.sku,_that.effectivePrice,_that.stock);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  Map<String, dynamic> options,  String sku, @JsonKey(fromJson: _money)  double effectivePrice,  int stock)  $default,) {final _that = this;
switch (_that) {
case _ProductVariantModel():
return $default(_that.id,_that.options,_that.sku,_that.effectivePrice,_that.stock);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  Map<String, dynamic> options,  String sku, @JsonKey(fromJson: _money)  double effectivePrice,  int stock)?  $default,) {final _that = this;
switch (_that) {
case _ProductVariantModel() when $default != null:
return $default(_that.id,_that.options,_that.sku,_that.effectivePrice,_that.stock);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _ProductVariantModel extends ProductVariantModel {
  const _ProductVariantModel({required this.id, final  Map<String, dynamic> options = const <String, dynamic>{}, this.sku = '', @JsonKey(fromJson: _money) required this.effectivePrice, this.stock = 0}): _options = options,super._();
  factory _ProductVariantModel.fromJson(Map<String, dynamic> json) => _$ProductVariantModelFromJson(json);

@override final  int id;
 final  Map<String, dynamic> _options;
@override@JsonKey() Map<String, dynamic> get options {
  if (_options is EqualUnmodifiableMapView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_options);
}

@override@JsonKey() final  String sku;
@override@JsonKey(fromJson: _money) final  double effectivePrice;
@override@JsonKey() final  int stock;

/// Create a copy of ProductVariantModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductVariantModelCopyWith<_ProductVariantModel> get copyWith => __$ProductVariantModelCopyWithImpl<_ProductVariantModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductVariantModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductVariantModel&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other._options, _options)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.effectivePrice, effectivePrice) || other.effectivePrice == effectivePrice)&&(identical(other.stock, stock) || other.stock == stock));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,const DeepCollectionEquality().hash(_options),sku,effectivePrice,stock);

@override
String toString() {
  return 'ProductVariantModel(id: $id, options: $options, sku: $sku, effectivePrice: $effectivePrice, stock: $stock)';
}


}

/// @nodoc
abstract mixin class _$ProductVariantModelCopyWith<$Res> implements $ProductVariantModelCopyWith<$Res> {
  factory _$ProductVariantModelCopyWith(_ProductVariantModel value, $Res Function(_ProductVariantModel) _then) = __$ProductVariantModelCopyWithImpl;
@override @useResult
$Res call({
 int id, Map<String, dynamic> options, String sku,@JsonKey(fromJson: _money) double effectivePrice, int stock
});




}
/// @nodoc
class __$ProductVariantModelCopyWithImpl<$Res>
    implements _$ProductVariantModelCopyWith<$Res> {
  __$ProductVariantModelCopyWithImpl(this._self, this._then);

  final _ProductVariantModel _self;
  final $Res Function(_ProductVariantModel) _then;

/// Create a copy of ProductVariantModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? options = null,Object? sku = null,Object? effectivePrice = null,Object? stock = null,}) {
  return _then(_ProductVariantModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,effectivePrice: null == effectivePrice ? _self.effectivePrice : effectivePrice // ignore: cast_nullable_to_non_nullable
as double,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ProductDetailModel {

 String get id; String get slug; String get name; CategoryModel? get category; BrandModel? get brand;@JsonKey(fromJson: _money) double get price;@JsonKey(fromJson: _moneyOrNull) double? get compareAtPrice; int get discountPercent; String? get image; String? get thumbnail;@JsonKey(fromJson: _money) double get ratingAvg; int get ratingCount; int get soldCount; String get stockStatus; bool get isFavorite; String get description; String get sku; int get stock; bool get allowBackorder; int? get backorderLeadTime; String get videoUrl; String get fit; String get season; List<ProductImageModel> get images; List<ProductAttributeModel> get attributes; List<ProductVariantModel> get variants; List<String> get sizes; List<ColorModel> get colors; List<ProductCardModel> get similar;
/// Create a copy of ProductDetailModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductDetailModelCopyWith<ProductDetailModel> get copyWith => _$ProductDetailModelCopyWithImpl<ProductDetailModel>(this as ProductDetailModel, _$identity);

  /// Serializes this ProductDetailModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductDetailModel&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.brand, brand) || other.brand == brand)&&(identical(other.price, price) || other.price == price)&&(identical(other.compareAtPrice, compareAtPrice) || other.compareAtPrice == compareAtPrice)&&(identical(other.discountPercent, discountPercent) || other.discountPercent == discountPercent)&&(identical(other.image, image) || other.image == image)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&(identical(other.ratingAvg, ratingAvg) || other.ratingAvg == ratingAvg)&&(identical(other.ratingCount, ratingCount) || other.ratingCount == ratingCount)&&(identical(other.soldCount, soldCount) || other.soldCount == soldCount)&&(identical(other.stockStatus, stockStatus) || other.stockStatus == stockStatus)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.description, description) || other.description == description)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.stock, stock) || other.stock == stock)&&(identical(other.allowBackorder, allowBackorder) || other.allowBackorder == allowBackorder)&&(identical(other.backorderLeadTime, backorderLeadTime) || other.backorderLeadTime == backorderLeadTime)&&(identical(other.videoUrl, videoUrl) || other.videoUrl == videoUrl)&&(identical(other.fit, fit) || other.fit == fit)&&(identical(other.season, season) || other.season == season)&&const DeepCollectionEquality().equals(other.images, images)&&const DeepCollectionEquality().equals(other.attributes, attributes)&&const DeepCollectionEquality().equals(other.variants, variants)&&const DeepCollectionEquality().equals(other.sizes, sizes)&&const DeepCollectionEquality().equals(other.colors, colors)&&const DeepCollectionEquality().equals(other.similar, similar));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,slug,name,category,brand,price,compareAtPrice,discountPercent,image,thumbnail,ratingAvg,ratingCount,soldCount,stockStatus,isFavorite,description,sku,stock,allowBackorder,backorderLeadTime,videoUrl,fit,season,const DeepCollectionEquality().hash(images),const DeepCollectionEquality().hash(attributes),const DeepCollectionEquality().hash(variants),const DeepCollectionEquality().hash(sizes),const DeepCollectionEquality().hash(colors),const DeepCollectionEquality().hash(similar)]);

@override
String toString() {
  return 'ProductDetailModel(id: $id, slug: $slug, name: $name, category: $category, brand: $brand, price: $price, compareAtPrice: $compareAtPrice, discountPercent: $discountPercent, image: $image, thumbnail: $thumbnail, ratingAvg: $ratingAvg, ratingCount: $ratingCount, soldCount: $soldCount, stockStatus: $stockStatus, isFavorite: $isFavorite, description: $description, sku: $sku, stock: $stock, allowBackorder: $allowBackorder, backorderLeadTime: $backorderLeadTime, videoUrl: $videoUrl, fit: $fit, season: $season, images: $images, attributes: $attributes, variants: $variants, sizes: $sizes, colors: $colors, similar: $similar)';
}


}

/// @nodoc
abstract mixin class $ProductDetailModelCopyWith<$Res>  {
  factory $ProductDetailModelCopyWith(ProductDetailModel value, $Res Function(ProductDetailModel) _then) = _$ProductDetailModelCopyWithImpl;
@useResult
$Res call({
 String id, String slug, String name, CategoryModel? category, BrandModel? brand,@JsonKey(fromJson: _money) double price,@JsonKey(fromJson: _moneyOrNull) double? compareAtPrice, int discountPercent, String? image, String? thumbnail,@JsonKey(fromJson: _money) double ratingAvg, int ratingCount, int soldCount, String stockStatus, bool isFavorite, String description, String sku, int stock, bool allowBackorder, int? backorderLeadTime, String videoUrl, String fit, String season, List<ProductImageModel> images, List<ProductAttributeModel> attributes, List<ProductVariantModel> variants, List<String> sizes, List<ColorModel> colors, List<ProductCardModel> similar
});


$CategoryModelCopyWith<$Res>? get category;$BrandModelCopyWith<$Res>? get brand;

}
/// @nodoc
class _$ProductDetailModelCopyWithImpl<$Res>
    implements $ProductDetailModelCopyWith<$Res> {
  _$ProductDetailModelCopyWithImpl(this._self, this._then);

  final ProductDetailModel _self;
  final $Res Function(ProductDetailModel) _then;

/// Create a copy of ProductDetailModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? category = freezed,Object? brand = freezed,Object? price = null,Object? compareAtPrice = freezed,Object? discountPercent = null,Object? image = freezed,Object? thumbnail = freezed,Object? ratingAvg = null,Object? ratingCount = null,Object? soldCount = null,Object? stockStatus = null,Object? isFavorite = null,Object? description = null,Object? sku = null,Object? stock = null,Object? allowBackorder = null,Object? backorderLeadTime = freezed,Object? videoUrl = null,Object? fit = null,Object? season = null,Object? images = null,Object? attributes = null,Object? variants = null,Object? sizes = null,Object? colors = null,Object? similar = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as CategoryModel?,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as BrandModel?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,compareAtPrice: freezed == compareAtPrice ? _self.compareAtPrice : compareAtPrice // ignore: cast_nullable_to_non_nullable
as double?,discountPercent: null == discountPercent ? _self.discountPercent : discountPercent // ignore: cast_nullable_to_non_nullable
as int,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,ratingCount: null == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int,soldCount: null == soldCount ? _self.soldCount : soldCount // ignore: cast_nullable_to_non_nullable
as int,stockStatus: null == stockStatus ? _self.stockStatus : stockStatus // ignore: cast_nullable_to_non_nullable
as String,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,allowBackorder: null == allowBackorder ? _self.allowBackorder : allowBackorder // ignore: cast_nullable_to_non_nullable
as bool,backorderLeadTime: freezed == backorderLeadTime ? _self.backorderLeadTime : backorderLeadTime // ignore: cast_nullable_to_non_nullable
as int?,videoUrl: null == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String,fit: null == fit ? _self.fit : fit // ignore: cast_nullable_to_non_nullable
as String,season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as String,images: null == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<ProductImageModel>,attributes: null == attributes ? _self.attributes : attributes // ignore: cast_nullable_to_non_nullable
as List<ProductAttributeModel>,variants: null == variants ? _self.variants : variants // ignore: cast_nullable_to_non_nullable
as List<ProductVariantModel>,sizes: null == sizes ? _self.sizes : sizes // ignore: cast_nullable_to_non_nullable
as List<String>,colors: null == colors ? _self.colors : colors // ignore: cast_nullable_to_non_nullable
as List<ColorModel>,similar: null == similar ? _self.similar : similar // ignore: cast_nullable_to_non_nullable
as List<ProductCardModel>,
  ));
}
/// Create a copy of ProductDetailModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryModelCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $CategoryModelCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}/// Create a copy of ProductDetailModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BrandModelCopyWith<$Res>? get brand {
    if (_self.brand == null) {
    return null;
  }

  return $BrandModelCopyWith<$Res>(_self.brand!, (value) {
    return _then(_self.copyWith(brand: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProductDetailModel].
extension ProductDetailModelPatterns on ProductDetailModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductDetailModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductDetailModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductDetailModel value)  $default,){
final _that = this;
switch (_that) {
case _ProductDetailModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductDetailModel value)?  $default,){
final _that = this;
switch (_that) {
case _ProductDetailModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  CategoryModel? category,  BrandModel? brand, @JsonKey(fromJson: _money)  double price, @JsonKey(fromJson: _moneyOrNull)  double? compareAtPrice,  int discountPercent,  String? image,  String? thumbnail, @JsonKey(fromJson: _money)  double ratingAvg,  int ratingCount,  int soldCount,  String stockStatus,  bool isFavorite,  String description,  String sku,  int stock,  bool allowBackorder,  int? backorderLeadTime,  String videoUrl,  String fit,  String season,  List<ProductImageModel> images,  List<ProductAttributeModel> attributes,  List<ProductVariantModel> variants,  List<String> sizes,  List<ColorModel> colors,  List<ProductCardModel> similar)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductDetailModel() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.category,_that.brand,_that.price,_that.compareAtPrice,_that.discountPercent,_that.image,_that.thumbnail,_that.ratingAvg,_that.ratingCount,_that.soldCount,_that.stockStatus,_that.isFavorite,_that.description,_that.sku,_that.stock,_that.allowBackorder,_that.backorderLeadTime,_that.videoUrl,_that.fit,_that.season,_that.images,_that.attributes,_that.variants,_that.sizes,_that.colors,_that.similar);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slug,  String name,  CategoryModel? category,  BrandModel? brand, @JsonKey(fromJson: _money)  double price, @JsonKey(fromJson: _moneyOrNull)  double? compareAtPrice,  int discountPercent,  String? image,  String? thumbnail, @JsonKey(fromJson: _money)  double ratingAvg,  int ratingCount,  int soldCount,  String stockStatus,  bool isFavorite,  String description,  String sku,  int stock,  bool allowBackorder,  int? backorderLeadTime,  String videoUrl,  String fit,  String season,  List<ProductImageModel> images,  List<ProductAttributeModel> attributes,  List<ProductVariantModel> variants,  List<String> sizes,  List<ColorModel> colors,  List<ProductCardModel> similar)  $default,) {final _that = this;
switch (_that) {
case _ProductDetailModel():
return $default(_that.id,_that.slug,_that.name,_that.category,_that.brand,_that.price,_that.compareAtPrice,_that.discountPercent,_that.image,_that.thumbnail,_that.ratingAvg,_that.ratingCount,_that.soldCount,_that.stockStatus,_that.isFavorite,_that.description,_that.sku,_that.stock,_that.allowBackorder,_that.backorderLeadTime,_that.videoUrl,_that.fit,_that.season,_that.images,_that.attributes,_that.variants,_that.sizes,_that.colors,_that.similar);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slug,  String name,  CategoryModel? category,  BrandModel? brand, @JsonKey(fromJson: _money)  double price, @JsonKey(fromJson: _moneyOrNull)  double? compareAtPrice,  int discountPercent,  String? image,  String? thumbnail, @JsonKey(fromJson: _money)  double ratingAvg,  int ratingCount,  int soldCount,  String stockStatus,  bool isFavorite,  String description,  String sku,  int stock,  bool allowBackorder,  int? backorderLeadTime,  String videoUrl,  String fit,  String season,  List<ProductImageModel> images,  List<ProductAttributeModel> attributes,  List<ProductVariantModel> variants,  List<String> sizes,  List<ColorModel> colors,  List<ProductCardModel> similar)?  $default,) {final _that = this;
switch (_that) {
case _ProductDetailModel() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.category,_that.brand,_that.price,_that.compareAtPrice,_that.discountPercent,_that.image,_that.thumbnail,_that.ratingAvg,_that.ratingCount,_that.soldCount,_that.stockStatus,_that.isFavorite,_that.description,_that.sku,_that.stock,_that.allowBackorder,_that.backorderLeadTime,_that.videoUrl,_that.fit,_that.season,_that.images,_that.attributes,_that.variants,_that.sizes,_that.colors,_that.similar);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _ProductDetailModel extends ProductDetailModel {
  const _ProductDetailModel({required this.id, required this.slug, required this.name, this.category, this.brand, @JsonKey(fromJson: _money) required this.price, @JsonKey(fromJson: _moneyOrNull) this.compareAtPrice, this.discountPercent = 0, this.image, this.thumbnail, @JsonKey(fromJson: _money) this.ratingAvg = 0, this.ratingCount = 0, this.soldCount = 0, this.stockStatus = 'in_stock', this.isFavorite = false, this.description = '', this.sku = '', this.stock = 0, this.allowBackorder = false, this.backorderLeadTime, this.videoUrl = '', this.fit = '', this.season = '', final  List<ProductImageModel> images = const <ProductImageModel>[], final  List<ProductAttributeModel> attributes = const <ProductAttributeModel>[], final  List<ProductVariantModel> variants = const <ProductVariantModel>[], final  List<String> sizes = const <String>[], final  List<ColorModel> colors = const <ColorModel>[], final  List<ProductCardModel> similar = const <ProductCardModel>[]}): _images = images,_attributes = attributes,_variants = variants,_sizes = sizes,_colors = colors,_similar = similar,super._();
  factory _ProductDetailModel.fromJson(Map<String, dynamic> json) => _$ProductDetailModelFromJson(json);

@override final  String id;
@override final  String slug;
@override final  String name;
@override final  CategoryModel? category;
@override final  BrandModel? brand;
@override@JsonKey(fromJson: _money) final  double price;
@override@JsonKey(fromJson: _moneyOrNull) final  double? compareAtPrice;
@override@JsonKey() final  int discountPercent;
@override final  String? image;
@override final  String? thumbnail;
@override@JsonKey(fromJson: _money) final  double ratingAvg;
@override@JsonKey() final  int ratingCount;
@override@JsonKey() final  int soldCount;
@override@JsonKey() final  String stockStatus;
@override@JsonKey() final  bool isFavorite;
@override@JsonKey() final  String description;
@override@JsonKey() final  String sku;
@override@JsonKey() final  int stock;
@override@JsonKey() final  bool allowBackorder;
@override final  int? backorderLeadTime;
@override@JsonKey() final  String videoUrl;
@override@JsonKey() final  String fit;
@override@JsonKey() final  String season;
 final  List<ProductImageModel> _images;
@override@JsonKey() List<ProductImageModel> get images {
  if (_images is EqualUnmodifiableListView) return _images;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_images);
}

 final  List<ProductAttributeModel> _attributes;
@override@JsonKey() List<ProductAttributeModel> get attributes {
  if (_attributes is EqualUnmodifiableListView) return _attributes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attributes);
}

 final  List<ProductVariantModel> _variants;
@override@JsonKey() List<ProductVariantModel> get variants {
  if (_variants is EqualUnmodifiableListView) return _variants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_variants);
}

 final  List<String> _sizes;
@override@JsonKey() List<String> get sizes {
  if (_sizes is EqualUnmodifiableListView) return _sizes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sizes);
}

 final  List<ColorModel> _colors;
@override@JsonKey() List<ColorModel> get colors {
  if (_colors is EqualUnmodifiableListView) return _colors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_colors);
}

 final  List<ProductCardModel> _similar;
@override@JsonKey() List<ProductCardModel> get similar {
  if (_similar is EqualUnmodifiableListView) return _similar;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_similar);
}


/// Create a copy of ProductDetailModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductDetailModelCopyWith<_ProductDetailModel> get copyWith => __$ProductDetailModelCopyWithImpl<_ProductDetailModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductDetailModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductDetailModel&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.brand, brand) || other.brand == brand)&&(identical(other.price, price) || other.price == price)&&(identical(other.compareAtPrice, compareAtPrice) || other.compareAtPrice == compareAtPrice)&&(identical(other.discountPercent, discountPercent) || other.discountPercent == discountPercent)&&(identical(other.image, image) || other.image == image)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&(identical(other.ratingAvg, ratingAvg) || other.ratingAvg == ratingAvg)&&(identical(other.ratingCount, ratingCount) || other.ratingCount == ratingCount)&&(identical(other.soldCount, soldCount) || other.soldCount == soldCount)&&(identical(other.stockStatus, stockStatus) || other.stockStatus == stockStatus)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.description, description) || other.description == description)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.stock, stock) || other.stock == stock)&&(identical(other.allowBackorder, allowBackorder) || other.allowBackorder == allowBackorder)&&(identical(other.backorderLeadTime, backorderLeadTime) || other.backorderLeadTime == backorderLeadTime)&&(identical(other.videoUrl, videoUrl) || other.videoUrl == videoUrl)&&(identical(other.fit, fit) || other.fit == fit)&&(identical(other.season, season) || other.season == season)&&const DeepCollectionEquality().equals(other._images, _images)&&const DeepCollectionEquality().equals(other._attributes, _attributes)&&const DeepCollectionEquality().equals(other._variants, _variants)&&const DeepCollectionEquality().equals(other._sizes, _sizes)&&const DeepCollectionEquality().equals(other._colors, _colors)&&const DeepCollectionEquality().equals(other._similar, _similar));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,slug,name,category,brand,price,compareAtPrice,discountPercent,image,thumbnail,ratingAvg,ratingCount,soldCount,stockStatus,isFavorite,description,sku,stock,allowBackorder,backorderLeadTime,videoUrl,fit,season,const DeepCollectionEquality().hash(_images),const DeepCollectionEquality().hash(_attributes),const DeepCollectionEquality().hash(_variants),const DeepCollectionEquality().hash(_sizes),const DeepCollectionEquality().hash(_colors),const DeepCollectionEquality().hash(_similar)]);

@override
String toString() {
  return 'ProductDetailModel(id: $id, slug: $slug, name: $name, category: $category, brand: $brand, price: $price, compareAtPrice: $compareAtPrice, discountPercent: $discountPercent, image: $image, thumbnail: $thumbnail, ratingAvg: $ratingAvg, ratingCount: $ratingCount, soldCount: $soldCount, stockStatus: $stockStatus, isFavorite: $isFavorite, description: $description, sku: $sku, stock: $stock, allowBackorder: $allowBackorder, backorderLeadTime: $backorderLeadTime, videoUrl: $videoUrl, fit: $fit, season: $season, images: $images, attributes: $attributes, variants: $variants, sizes: $sizes, colors: $colors, similar: $similar)';
}


}

/// @nodoc
abstract mixin class _$ProductDetailModelCopyWith<$Res> implements $ProductDetailModelCopyWith<$Res> {
  factory _$ProductDetailModelCopyWith(_ProductDetailModel value, $Res Function(_ProductDetailModel) _then) = __$ProductDetailModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String slug, String name, CategoryModel? category, BrandModel? brand,@JsonKey(fromJson: _money) double price,@JsonKey(fromJson: _moneyOrNull) double? compareAtPrice, int discountPercent, String? image, String? thumbnail,@JsonKey(fromJson: _money) double ratingAvg, int ratingCount, int soldCount, String stockStatus, bool isFavorite, String description, String sku, int stock, bool allowBackorder, int? backorderLeadTime, String videoUrl, String fit, String season, List<ProductImageModel> images, List<ProductAttributeModel> attributes, List<ProductVariantModel> variants, List<String> sizes, List<ColorModel> colors, List<ProductCardModel> similar
});


@override $CategoryModelCopyWith<$Res>? get category;@override $BrandModelCopyWith<$Res>? get brand;

}
/// @nodoc
class __$ProductDetailModelCopyWithImpl<$Res>
    implements _$ProductDetailModelCopyWith<$Res> {
  __$ProductDetailModelCopyWithImpl(this._self, this._then);

  final _ProductDetailModel _self;
  final $Res Function(_ProductDetailModel) _then;

/// Create a copy of ProductDetailModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? category = freezed,Object? brand = freezed,Object? price = null,Object? compareAtPrice = freezed,Object? discountPercent = null,Object? image = freezed,Object? thumbnail = freezed,Object? ratingAvg = null,Object? ratingCount = null,Object? soldCount = null,Object? stockStatus = null,Object? isFavorite = null,Object? description = null,Object? sku = null,Object? stock = null,Object? allowBackorder = null,Object? backorderLeadTime = freezed,Object? videoUrl = null,Object? fit = null,Object? season = null,Object? images = null,Object? attributes = null,Object? variants = null,Object? sizes = null,Object? colors = null,Object? similar = null,}) {
  return _then(_ProductDetailModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as CategoryModel?,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as BrandModel?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,compareAtPrice: freezed == compareAtPrice ? _self.compareAtPrice : compareAtPrice // ignore: cast_nullable_to_non_nullable
as double?,discountPercent: null == discountPercent ? _self.discountPercent : discountPercent // ignore: cast_nullable_to_non_nullable
as int,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,ratingCount: null == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int,soldCount: null == soldCount ? _self.soldCount : soldCount // ignore: cast_nullable_to_non_nullable
as int,stockStatus: null == stockStatus ? _self.stockStatus : stockStatus // ignore: cast_nullable_to_non_nullable
as String,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,allowBackorder: null == allowBackorder ? _self.allowBackorder : allowBackorder // ignore: cast_nullable_to_non_nullable
as bool,backorderLeadTime: freezed == backorderLeadTime ? _self.backorderLeadTime : backorderLeadTime // ignore: cast_nullable_to_non_nullable
as int?,videoUrl: null == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String,fit: null == fit ? _self.fit : fit // ignore: cast_nullable_to_non_nullable
as String,season: null == season ? _self.season : season // ignore: cast_nullable_to_non_nullable
as String,images: null == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<ProductImageModel>,attributes: null == attributes ? _self._attributes : attributes // ignore: cast_nullable_to_non_nullable
as List<ProductAttributeModel>,variants: null == variants ? _self._variants : variants // ignore: cast_nullable_to_non_nullable
as List<ProductVariantModel>,sizes: null == sizes ? _self._sizes : sizes // ignore: cast_nullable_to_non_nullable
as List<String>,colors: null == colors ? _self._colors : colors // ignore: cast_nullable_to_non_nullable
as List<ColorModel>,similar: null == similar ? _self._similar : similar // ignore: cast_nullable_to_non_nullable
as List<ProductCardModel>,
  ));
}

/// Create a copy of ProductDetailModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryModelCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $CategoryModelCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}/// Create a copy of ProductDetailModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BrandModelCopyWith<$Res>? get brand {
    if (_self.brand == null) {
    return null;
  }

  return $BrandModelCopyWith<$Res>(_self.brand!, (value) {
    return _then(_self.copyWith(brand: value));
  });
}
}


/// @nodoc
mixin _$HomeTabModel {

 String get slug; String get name;
/// Create a copy of HomeTabModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeTabModelCopyWith<HomeTabModel> get copyWith => _$HomeTabModelCopyWithImpl<HomeTabModel>(this as HomeTabModel, _$identity);

  /// Serializes this HomeTabModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeTabModel&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,slug,name);

@override
String toString() {
  return 'HomeTabModel(slug: $slug, name: $name)';
}


}

/// @nodoc
abstract mixin class $HomeTabModelCopyWith<$Res>  {
  factory $HomeTabModelCopyWith(HomeTabModel value, $Res Function(HomeTabModel) _then) = _$HomeTabModelCopyWithImpl;
@useResult
$Res call({
 String slug, String name
});




}
/// @nodoc
class _$HomeTabModelCopyWithImpl<$Res>
    implements $HomeTabModelCopyWith<$Res> {
  _$HomeTabModelCopyWithImpl(this._self, this._then);

  final HomeTabModel _self;
  final $Res Function(HomeTabModel) _then;

/// Create a copy of HomeTabModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? slug = null,Object? name = null,}) {
  return _then(_self.copyWith(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeTabModel].
extension HomeTabModelPatterns on HomeTabModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeTabModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeTabModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeTabModel value)  $default,){
final _that = this;
switch (_that) {
case _HomeTabModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeTabModel value)?  $default,){
final _that = this;
switch (_that) {
case _HomeTabModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String slug,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeTabModel() when $default != null:
return $default(_that.slug,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String slug,  String name)  $default,) {final _that = this;
switch (_that) {
case _HomeTabModel():
return $default(_that.slug,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String slug,  String name)?  $default,) {final _that = this;
switch (_that) {
case _HomeTabModel() when $default != null:
return $default(_that.slug,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HomeTabModel implements HomeTabModel {
  const _HomeTabModel({required this.slug, required this.name});
  factory _HomeTabModel.fromJson(Map<String, dynamic> json) => _$HomeTabModelFromJson(json);

@override final  String slug;
@override final  String name;

/// Create a copy of HomeTabModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeTabModelCopyWith<_HomeTabModel> get copyWith => __$HomeTabModelCopyWithImpl<_HomeTabModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HomeTabModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeTabModel&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,slug,name);

@override
String toString() {
  return 'HomeTabModel(slug: $slug, name: $name)';
}


}

/// @nodoc
abstract mixin class _$HomeTabModelCopyWith<$Res> implements $HomeTabModelCopyWith<$Res> {
  factory _$HomeTabModelCopyWith(_HomeTabModel value, $Res Function(_HomeTabModel) _then) = __$HomeTabModelCopyWithImpl;
@override @useResult
$Res call({
 String slug, String name
});




}
/// @nodoc
class __$HomeTabModelCopyWithImpl<$Res>
    implements _$HomeTabModelCopyWith<$Res> {
  __$HomeTabModelCopyWithImpl(this._self, this._then);

  final _HomeTabModel _self;
  final $Res Function(_HomeTabModel) _then;

/// Create a copy of HomeTabModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? slug = null,Object? name = null,}) {
  return _then(_HomeTabModel(
slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$BannerModel {

 int get id; String get title; String get subtitle; String? get image; String get link; int get position;
/// Create a copy of BannerModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BannerModelCopyWith<BannerModel> get copyWith => _$BannerModelCopyWithImpl<BannerModel>(this as BannerModel, _$identity);

  /// Serializes this BannerModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BannerModel&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.image, image) || other.image == image)&&(identical(other.link, link) || other.link == link)&&(identical(other.position, position) || other.position == position));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,subtitle,image,link,position);

@override
String toString() {
  return 'BannerModel(id: $id, title: $title, subtitle: $subtitle, image: $image, link: $link, position: $position)';
}


}

/// @nodoc
abstract mixin class $BannerModelCopyWith<$Res>  {
  factory $BannerModelCopyWith(BannerModel value, $Res Function(BannerModel) _then) = _$BannerModelCopyWithImpl;
@useResult
$Res call({
 int id, String title, String subtitle, String? image, String link, int position
});




}
/// @nodoc
class _$BannerModelCopyWithImpl<$Res>
    implements $BannerModelCopyWith<$Res> {
  _$BannerModelCopyWithImpl(this._self, this._then);

  final BannerModel _self;
  final $Res Function(BannerModel) _then;

/// Create a copy of BannerModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? subtitle = null,Object? image = freezed,Object? link = null,Object? position = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,link: null == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [BannerModel].
extension BannerModelPatterns on BannerModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BannerModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BannerModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BannerModel value)  $default,){
final _that = this;
switch (_that) {
case _BannerModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BannerModel value)?  $default,){
final _that = this;
switch (_that) {
case _BannerModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String title,  String subtitle,  String? image,  String link,  int position)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BannerModel() when $default != null:
return $default(_that.id,_that.title,_that.subtitle,_that.image,_that.link,_that.position);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String title,  String subtitle,  String? image,  String link,  int position)  $default,) {final _that = this;
switch (_that) {
case _BannerModel():
return $default(_that.id,_that.title,_that.subtitle,_that.image,_that.link,_that.position);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String title,  String subtitle,  String? image,  String link,  int position)?  $default,) {final _that = this;
switch (_that) {
case _BannerModel() when $default != null:
return $default(_that.id,_that.title,_that.subtitle,_that.image,_that.link,_that.position);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BannerModel extends BannerModel {
  const _BannerModel({required this.id, this.title = '', this.subtitle = '', this.image, this.link = '', this.position = 0}): super._();
  factory _BannerModel.fromJson(Map<String, dynamic> json) => _$BannerModelFromJson(json);

@override final  int id;
@override@JsonKey() final  String title;
@override@JsonKey() final  String subtitle;
@override final  String? image;
@override@JsonKey() final  String link;
@override@JsonKey() final  int position;

/// Create a copy of BannerModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BannerModelCopyWith<_BannerModel> get copyWith => __$BannerModelCopyWithImpl<_BannerModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BannerModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BannerModel&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.image, image) || other.image == image)&&(identical(other.link, link) || other.link == link)&&(identical(other.position, position) || other.position == position));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,subtitle,image,link,position);

@override
String toString() {
  return 'BannerModel(id: $id, title: $title, subtitle: $subtitle, image: $image, link: $link, position: $position)';
}


}

/// @nodoc
abstract mixin class _$BannerModelCopyWith<$Res> implements $BannerModelCopyWith<$Res> {
  factory _$BannerModelCopyWith(_BannerModel value, $Res Function(_BannerModel) _then) = __$BannerModelCopyWithImpl;
@override @useResult
$Res call({
 int id, String title, String subtitle, String? image, String link, int position
});




}
/// @nodoc
class __$BannerModelCopyWithImpl<$Res>
    implements _$BannerModelCopyWith<$Res> {
  __$BannerModelCopyWithImpl(this._self, this._then);

  final _BannerModel _self;
  final $Res Function(_BannerModel) _then;

/// Create a copy of BannerModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? subtitle = null,Object? image = freezed,Object? link = null,Object? position = null,}) {
  return _then(_BannerModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,link: null == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PromoStripModel {

 String get text; String get link;
/// Create a copy of PromoStripModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PromoStripModelCopyWith<PromoStripModel> get copyWith => _$PromoStripModelCopyWithImpl<PromoStripModel>(this as PromoStripModel, _$identity);

  /// Serializes this PromoStripModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PromoStripModel&&(identical(other.text, text) || other.text == text)&&(identical(other.link, link) || other.link == link));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,text,link);

@override
String toString() {
  return 'PromoStripModel(text: $text, link: $link)';
}


}

/// @nodoc
abstract mixin class $PromoStripModelCopyWith<$Res>  {
  factory $PromoStripModelCopyWith(PromoStripModel value, $Res Function(PromoStripModel) _then) = _$PromoStripModelCopyWithImpl;
@useResult
$Res call({
 String text, String link
});




}
/// @nodoc
class _$PromoStripModelCopyWithImpl<$Res>
    implements $PromoStripModelCopyWith<$Res> {
  _$PromoStripModelCopyWithImpl(this._self, this._then);

  final PromoStripModel _self;
  final $Res Function(PromoStripModel) _then;

/// Create a copy of PromoStripModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? link = null,}) {
  return _then(_self.copyWith(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,link: null == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PromoStripModel].
extension PromoStripModelPatterns on PromoStripModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PromoStripModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PromoStripModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PromoStripModel value)  $default,){
final _that = this;
switch (_that) {
case _PromoStripModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PromoStripModel value)?  $default,){
final _that = this;
switch (_that) {
case _PromoStripModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String text,  String link)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PromoStripModel() when $default != null:
return $default(_that.text,_that.link);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String text,  String link)  $default,) {final _that = this;
switch (_that) {
case _PromoStripModel():
return $default(_that.text,_that.link);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String text,  String link)?  $default,) {final _that = this;
switch (_that) {
case _PromoStripModel() when $default != null:
return $default(_that.text,_that.link);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PromoStripModel extends PromoStripModel {
  const _PromoStripModel({this.text = '', this.link = ''}): super._();
  factory _PromoStripModel.fromJson(Map<String, dynamic> json) => _$PromoStripModelFromJson(json);

@override@JsonKey() final  String text;
@override@JsonKey() final  String link;

/// Create a copy of PromoStripModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PromoStripModelCopyWith<_PromoStripModel> get copyWith => __$PromoStripModelCopyWithImpl<_PromoStripModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PromoStripModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PromoStripModel&&(identical(other.text, text) || other.text == text)&&(identical(other.link, link) || other.link == link));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,text,link);

@override
String toString() {
  return 'PromoStripModel(text: $text, link: $link)';
}


}

/// @nodoc
abstract mixin class _$PromoStripModelCopyWith<$Res> implements $PromoStripModelCopyWith<$Res> {
  factory _$PromoStripModelCopyWith(_PromoStripModel value, $Res Function(_PromoStripModel) _then) = __$PromoStripModelCopyWithImpl;
@override @useResult
$Res call({
 String text, String link
});




}
/// @nodoc
class __$PromoStripModelCopyWithImpl<$Res>
    implements _$PromoStripModelCopyWith<$Res> {
  __$PromoStripModelCopyWithImpl(this._self, this._then);

  final _PromoStripModel _self;
  final $Res Function(_PromoStripModel) _then;

/// Create a copy of PromoStripModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? link = null,}) {
  return _then(_PromoStripModel(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,link: null == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$HomeFeedModel {

 List<HomeTabModel> get tabs; List<BannerModel> get banners; PromoStripModel? get promoStrip; List<CategoryModel> get categories; List<ProductCardModel> get newProducts; List<ProductCardModel> get dailyDeals; List<ProductCardModel> get bestSellers;// `null` côté API pour un invité ou un profil vide.
@JsonKey(defaultValue: <ProductCardModel>[]) List<ProductCardModel>? get forYou;
/// Create a copy of HomeFeedModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeFeedModelCopyWith<HomeFeedModel> get copyWith => _$HomeFeedModelCopyWithImpl<HomeFeedModel>(this as HomeFeedModel, _$identity);

  /// Serializes this HomeFeedModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeFeedModel&&const DeepCollectionEquality().equals(other.tabs, tabs)&&const DeepCollectionEquality().equals(other.banners, banners)&&(identical(other.promoStrip, promoStrip) || other.promoStrip == promoStrip)&&const DeepCollectionEquality().equals(other.categories, categories)&&const DeepCollectionEquality().equals(other.newProducts, newProducts)&&const DeepCollectionEquality().equals(other.dailyDeals, dailyDeals)&&const DeepCollectionEquality().equals(other.bestSellers, bestSellers)&&const DeepCollectionEquality().equals(other.forYou, forYou));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(tabs),const DeepCollectionEquality().hash(banners),promoStrip,const DeepCollectionEquality().hash(categories),const DeepCollectionEquality().hash(newProducts),const DeepCollectionEquality().hash(dailyDeals),const DeepCollectionEquality().hash(bestSellers),const DeepCollectionEquality().hash(forYou));

@override
String toString() {
  return 'HomeFeedModel(tabs: $tabs, banners: $banners, promoStrip: $promoStrip, categories: $categories, newProducts: $newProducts, dailyDeals: $dailyDeals, bestSellers: $bestSellers, forYou: $forYou)';
}


}

/// @nodoc
abstract mixin class $HomeFeedModelCopyWith<$Res>  {
  factory $HomeFeedModelCopyWith(HomeFeedModel value, $Res Function(HomeFeedModel) _then) = _$HomeFeedModelCopyWithImpl;
@useResult
$Res call({
 List<HomeTabModel> tabs, List<BannerModel> banners, PromoStripModel? promoStrip, List<CategoryModel> categories, List<ProductCardModel> newProducts, List<ProductCardModel> dailyDeals, List<ProductCardModel> bestSellers,@JsonKey(defaultValue: <ProductCardModel>[]) List<ProductCardModel>? forYou
});


$PromoStripModelCopyWith<$Res>? get promoStrip;

}
/// @nodoc
class _$HomeFeedModelCopyWithImpl<$Res>
    implements $HomeFeedModelCopyWith<$Res> {
  _$HomeFeedModelCopyWithImpl(this._self, this._then);

  final HomeFeedModel _self;
  final $Res Function(HomeFeedModel) _then;

/// Create a copy of HomeFeedModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tabs = null,Object? banners = null,Object? promoStrip = freezed,Object? categories = null,Object? newProducts = null,Object? dailyDeals = null,Object? bestSellers = null,Object? forYou = freezed,}) {
  return _then(_self.copyWith(
tabs: null == tabs ? _self.tabs : tabs // ignore: cast_nullable_to_non_nullable
as List<HomeTabModel>,banners: null == banners ? _self.banners : banners // ignore: cast_nullable_to_non_nullable
as List<BannerModel>,promoStrip: freezed == promoStrip ? _self.promoStrip : promoStrip // ignore: cast_nullable_to_non_nullable
as PromoStripModel?,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<CategoryModel>,newProducts: null == newProducts ? _self.newProducts : newProducts // ignore: cast_nullable_to_non_nullable
as List<ProductCardModel>,dailyDeals: null == dailyDeals ? _self.dailyDeals : dailyDeals // ignore: cast_nullable_to_non_nullable
as List<ProductCardModel>,bestSellers: null == bestSellers ? _self.bestSellers : bestSellers // ignore: cast_nullable_to_non_nullable
as List<ProductCardModel>,forYou: freezed == forYou ? _self.forYou : forYou // ignore: cast_nullable_to_non_nullable
as List<ProductCardModel>?,
  ));
}
/// Create a copy of HomeFeedModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PromoStripModelCopyWith<$Res>? get promoStrip {
    if (_self.promoStrip == null) {
    return null;
  }

  return $PromoStripModelCopyWith<$Res>(_self.promoStrip!, (value) {
    return _then(_self.copyWith(promoStrip: value));
  });
}
}


/// Adds pattern-matching-related methods to [HomeFeedModel].
extension HomeFeedModelPatterns on HomeFeedModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeFeedModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeFeedModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeFeedModel value)  $default,){
final _that = this;
switch (_that) {
case _HomeFeedModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeFeedModel value)?  $default,){
final _that = this;
switch (_that) {
case _HomeFeedModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<HomeTabModel> tabs,  List<BannerModel> banners,  PromoStripModel? promoStrip,  List<CategoryModel> categories,  List<ProductCardModel> newProducts,  List<ProductCardModel> dailyDeals,  List<ProductCardModel> bestSellers, @JsonKey(defaultValue: <ProductCardModel>[])  List<ProductCardModel>? forYou)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeFeedModel() when $default != null:
return $default(_that.tabs,_that.banners,_that.promoStrip,_that.categories,_that.newProducts,_that.dailyDeals,_that.bestSellers,_that.forYou);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<HomeTabModel> tabs,  List<BannerModel> banners,  PromoStripModel? promoStrip,  List<CategoryModel> categories,  List<ProductCardModel> newProducts,  List<ProductCardModel> dailyDeals,  List<ProductCardModel> bestSellers, @JsonKey(defaultValue: <ProductCardModel>[])  List<ProductCardModel>? forYou)  $default,) {final _that = this;
switch (_that) {
case _HomeFeedModel():
return $default(_that.tabs,_that.banners,_that.promoStrip,_that.categories,_that.newProducts,_that.dailyDeals,_that.bestSellers,_that.forYou);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<HomeTabModel> tabs,  List<BannerModel> banners,  PromoStripModel? promoStrip,  List<CategoryModel> categories,  List<ProductCardModel> newProducts,  List<ProductCardModel> dailyDeals,  List<ProductCardModel> bestSellers, @JsonKey(defaultValue: <ProductCardModel>[])  List<ProductCardModel>? forYou)?  $default,) {final _that = this;
switch (_that) {
case _HomeFeedModel() when $default != null:
return $default(_that.tabs,_that.banners,_that.promoStrip,_that.categories,_that.newProducts,_that.dailyDeals,_that.bestSellers,_that.forYou);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _HomeFeedModel extends HomeFeedModel {
  const _HomeFeedModel({final  List<HomeTabModel> tabs = const <HomeTabModel>[], final  List<BannerModel> banners = const <BannerModel>[], this.promoStrip, final  List<CategoryModel> categories = const <CategoryModel>[], final  List<ProductCardModel> newProducts = const <ProductCardModel>[], final  List<ProductCardModel> dailyDeals = const <ProductCardModel>[], final  List<ProductCardModel> bestSellers = const <ProductCardModel>[], @JsonKey(defaultValue: <ProductCardModel>[]) final  List<ProductCardModel>? forYou}): _tabs = tabs,_banners = banners,_categories = categories,_newProducts = newProducts,_dailyDeals = dailyDeals,_bestSellers = bestSellers,_forYou = forYou,super._();
  factory _HomeFeedModel.fromJson(Map<String, dynamic> json) => _$HomeFeedModelFromJson(json);

 final  List<HomeTabModel> _tabs;
@override@JsonKey() List<HomeTabModel> get tabs {
  if (_tabs is EqualUnmodifiableListView) return _tabs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tabs);
}

 final  List<BannerModel> _banners;
@override@JsonKey() List<BannerModel> get banners {
  if (_banners is EqualUnmodifiableListView) return _banners;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_banners);
}

@override final  PromoStripModel? promoStrip;
 final  List<CategoryModel> _categories;
@override@JsonKey() List<CategoryModel> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

 final  List<ProductCardModel> _newProducts;
@override@JsonKey() List<ProductCardModel> get newProducts {
  if (_newProducts is EqualUnmodifiableListView) return _newProducts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_newProducts);
}

 final  List<ProductCardModel> _dailyDeals;
@override@JsonKey() List<ProductCardModel> get dailyDeals {
  if (_dailyDeals is EqualUnmodifiableListView) return _dailyDeals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dailyDeals);
}

 final  List<ProductCardModel> _bestSellers;
@override@JsonKey() List<ProductCardModel> get bestSellers {
  if (_bestSellers is EqualUnmodifiableListView) return _bestSellers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bestSellers);
}

// `null` côté API pour un invité ou un profil vide.
 final  List<ProductCardModel>? _forYou;
// `null` côté API pour un invité ou un profil vide.
@override@JsonKey(defaultValue: <ProductCardModel>[]) List<ProductCardModel>? get forYou {
  final value = _forYou;
  if (value == null) return null;
  if (_forYou is EqualUnmodifiableListView) return _forYou;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of HomeFeedModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeFeedModelCopyWith<_HomeFeedModel> get copyWith => __$HomeFeedModelCopyWithImpl<_HomeFeedModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HomeFeedModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeFeedModel&&const DeepCollectionEquality().equals(other._tabs, _tabs)&&const DeepCollectionEquality().equals(other._banners, _banners)&&(identical(other.promoStrip, promoStrip) || other.promoStrip == promoStrip)&&const DeepCollectionEquality().equals(other._categories, _categories)&&const DeepCollectionEquality().equals(other._newProducts, _newProducts)&&const DeepCollectionEquality().equals(other._dailyDeals, _dailyDeals)&&const DeepCollectionEquality().equals(other._bestSellers, _bestSellers)&&const DeepCollectionEquality().equals(other._forYou, _forYou));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_tabs),const DeepCollectionEquality().hash(_banners),promoStrip,const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_newProducts),const DeepCollectionEquality().hash(_dailyDeals),const DeepCollectionEquality().hash(_bestSellers),const DeepCollectionEquality().hash(_forYou));

@override
String toString() {
  return 'HomeFeedModel(tabs: $tabs, banners: $banners, promoStrip: $promoStrip, categories: $categories, newProducts: $newProducts, dailyDeals: $dailyDeals, bestSellers: $bestSellers, forYou: $forYou)';
}


}

/// @nodoc
abstract mixin class _$HomeFeedModelCopyWith<$Res> implements $HomeFeedModelCopyWith<$Res> {
  factory _$HomeFeedModelCopyWith(_HomeFeedModel value, $Res Function(_HomeFeedModel) _then) = __$HomeFeedModelCopyWithImpl;
@override @useResult
$Res call({
 List<HomeTabModel> tabs, List<BannerModel> banners, PromoStripModel? promoStrip, List<CategoryModel> categories, List<ProductCardModel> newProducts, List<ProductCardModel> dailyDeals, List<ProductCardModel> bestSellers,@JsonKey(defaultValue: <ProductCardModel>[]) List<ProductCardModel>? forYou
});


@override $PromoStripModelCopyWith<$Res>? get promoStrip;

}
/// @nodoc
class __$HomeFeedModelCopyWithImpl<$Res>
    implements _$HomeFeedModelCopyWith<$Res> {
  __$HomeFeedModelCopyWithImpl(this._self, this._then);

  final _HomeFeedModel _self;
  final $Res Function(_HomeFeedModel) _then;

/// Create a copy of HomeFeedModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tabs = null,Object? banners = null,Object? promoStrip = freezed,Object? categories = null,Object? newProducts = null,Object? dailyDeals = null,Object? bestSellers = null,Object? forYou = freezed,}) {
  return _then(_HomeFeedModel(
tabs: null == tabs ? _self._tabs : tabs // ignore: cast_nullable_to_non_nullable
as List<HomeTabModel>,banners: null == banners ? _self._banners : banners // ignore: cast_nullable_to_non_nullable
as List<BannerModel>,promoStrip: freezed == promoStrip ? _self.promoStrip : promoStrip // ignore: cast_nullable_to_non_nullable
as PromoStripModel?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<CategoryModel>,newProducts: null == newProducts ? _self._newProducts : newProducts // ignore: cast_nullable_to_non_nullable
as List<ProductCardModel>,dailyDeals: null == dailyDeals ? _self._dailyDeals : dailyDeals // ignore: cast_nullable_to_non_nullable
as List<ProductCardModel>,bestSellers: null == bestSellers ? _self._bestSellers : bestSellers // ignore: cast_nullable_to_non_nullable
as List<ProductCardModel>,forYou: freezed == forYou ? _self._forYou : forYou // ignore: cast_nullable_to_non_nullable
as List<ProductCardModel>?,
  ));
}

/// Create a copy of HomeFeedModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PromoStripModelCopyWith<$Res>? get promoStrip {
    if (_self.promoStrip == null) {
    return null;
  }

  return $PromoStripModelCopyWith<$Res>(_self.promoStrip!, (value) {
    return _then(_self.copyWith(promoStrip: value));
  });
}
}


/// @nodoc
mixin _$PriceBoundsModel {

@JsonKey(fromJson: _money) double get min;@JsonKey(fromJson: _money) double get max;
/// Create a copy of PriceBoundsModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PriceBoundsModelCopyWith<PriceBoundsModel> get copyWith => _$PriceBoundsModelCopyWithImpl<PriceBoundsModel>(this as PriceBoundsModel, _$identity);

  /// Serializes this PriceBoundsModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PriceBoundsModel&&(identical(other.min, min) || other.min == min)&&(identical(other.max, max) || other.max == max));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,min,max);

@override
String toString() {
  return 'PriceBoundsModel(min: $min, max: $max)';
}


}

/// @nodoc
abstract mixin class $PriceBoundsModelCopyWith<$Res>  {
  factory $PriceBoundsModelCopyWith(PriceBoundsModel value, $Res Function(PriceBoundsModel) _then) = _$PriceBoundsModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _money) double min,@JsonKey(fromJson: _money) double max
});




}
/// @nodoc
class _$PriceBoundsModelCopyWithImpl<$Res>
    implements $PriceBoundsModelCopyWith<$Res> {
  _$PriceBoundsModelCopyWithImpl(this._self, this._then);

  final PriceBoundsModel _self;
  final $Res Function(PriceBoundsModel) _then;

/// Create a copy of PriceBoundsModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? min = null,Object? max = null,}) {
  return _then(_self.copyWith(
min: null == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as double,max: null == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [PriceBoundsModel].
extension PriceBoundsModelPatterns on PriceBoundsModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PriceBoundsModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PriceBoundsModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PriceBoundsModel value)  $default,){
final _that = this;
switch (_that) {
case _PriceBoundsModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PriceBoundsModel value)?  $default,){
final _that = this;
switch (_that) {
case _PriceBoundsModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _money)  double min, @JsonKey(fromJson: _money)  double max)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PriceBoundsModel() when $default != null:
return $default(_that.min,_that.max);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _money)  double min, @JsonKey(fromJson: _money)  double max)  $default,) {final _that = this;
switch (_that) {
case _PriceBoundsModel():
return $default(_that.min,_that.max);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _money)  double min, @JsonKey(fromJson: _money)  double max)?  $default,) {final _that = this;
switch (_that) {
case _PriceBoundsModel() when $default != null:
return $default(_that.min,_that.max);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PriceBoundsModel implements PriceBoundsModel {
  const _PriceBoundsModel({@JsonKey(fromJson: _money) this.min = 0, @JsonKey(fromJson: _money) this.max = 0});
  factory _PriceBoundsModel.fromJson(Map<String, dynamic> json) => _$PriceBoundsModelFromJson(json);

@override@JsonKey(fromJson: _money) final  double min;
@override@JsonKey(fromJson: _money) final  double max;

/// Create a copy of PriceBoundsModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PriceBoundsModelCopyWith<_PriceBoundsModel> get copyWith => __$PriceBoundsModelCopyWithImpl<_PriceBoundsModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PriceBoundsModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PriceBoundsModel&&(identical(other.min, min) || other.min == min)&&(identical(other.max, max) || other.max == max));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,min,max);

@override
String toString() {
  return 'PriceBoundsModel(min: $min, max: $max)';
}


}

/// @nodoc
abstract mixin class _$PriceBoundsModelCopyWith<$Res> implements $PriceBoundsModelCopyWith<$Res> {
  factory _$PriceBoundsModelCopyWith(_PriceBoundsModel value, $Res Function(_PriceBoundsModel) _then) = __$PriceBoundsModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _money) double min,@JsonKey(fromJson: _money) double max
});




}
/// @nodoc
class __$PriceBoundsModelCopyWithImpl<$Res>
    implements _$PriceBoundsModelCopyWith<$Res> {
  __$PriceBoundsModelCopyWithImpl(this._self, this._then);

  final _PriceBoundsModel _self;
  final $Res Function(_PriceBoundsModel) _then;

/// Create a copy of PriceBoundsModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? min = null,Object? max = null,}) {
  return _then(_PriceBoundsModel(
min: null == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as double,max: null == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$ProductFacetsModel {

 List<BrandModel> get brands; List<String> get sizes; List<ColorModel> get colors; List<String> get fits; List<String> get seasons;@JsonKey(name: 'age_ranges') List<String> get ageRanges; PriceBoundsModel? get price;
/// Create a copy of ProductFacetsModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductFacetsModelCopyWith<ProductFacetsModel> get copyWith => _$ProductFacetsModelCopyWithImpl<ProductFacetsModel>(this as ProductFacetsModel, _$identity);

  /// Serializes this ProductFacetsModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductFacetsModel&&const DeepCollectionEquality().equals(other.brands, brands)&&const DeepCollectionEquality().equals(other.sizes, sizes)&&const DeepCollectionEquality().equals(other.colors, colors)&&const DeepCollectionEquality().equals(other.fits, fits)&&const DeepCollectionEquality().equals(other.seasons, seasons)&&const DeepCollectionEquality().equals(other.ageRanges, ageRanges)&&(identical(other.price, price) || other.price == price));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(brands),const DeepCollectionEquality().hash(sizes),const DeepCollectionEquality().hash(colors),const DeepCollectionEquality().hash(fits),const DeepCollectionEquality().hash(seasons),const DeepCollectionEquality().hash(ageRanges),price);

@override
String toString() {
  return 'ProductFacetsModel(brands: $brands, sizes: $sizes, colors: $colors, fits: $fits, seasons: $seasons, ageRanges: $ageRanges, price: $price)';
}


}

/// @nodoc
abstract mixin class $ProductFacetsModelCopyWith<$Res>  {
  factory $ProductFacetsModelCopyWith(ProductFacetsModel value, $Res Function(ProductFacetsModel) _then) = _$ProductFacetsModelCopyWithImpl;
@useResult
$Res call({
 List<BrandModel> brands, List<String> sizes, List<ColorModel> colors, List<String> fits, List<String> seasons,@JsonKey(name: 'age_ranges') List<String> ageRanges, PriceBoundsModel? price
});


$PriceBoundsModelCopyWith<$Res>? get price;

}
/// @nodoc
class _$ProductFacetsModelCopyWithImpl<$Res>
    implements $ProductFacetsModelCopyWith<$Res> {
  _$ProductFacetsModelCopyWithImpl(this._self, this._then);

  final ProductFacetsModel _self;
  final $Res Function(ProductFacetsModel) _then;

/// Create a copy of ProductFacetsModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? brands = null,Object? sizes = null,Object? colors = null,Object? fits = null,Object? seasons = null,Object? ageRanges = null,Object? price = freezed,}) {
  return _then(_self.copyWith(
brands: null == brands ? _self.brands : brands // ignore: cast_nullable_to_non_nullable
as List<BrandModel>,sizes: null == sizes ? _self.sizes : sizes // ignore: cast_nullable_to_non_nullable
as List<String>,colors: null == colors ? _self.colors : colors // ignore: cast_nullable_to_non_nullable
as List<ColorModel>,fits: null == fits ? _self.fits : fits // ignore: cast_nullable_to_non_nullable
as List<String>,seasons: null == seasons ? _self.seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<String>,ageRanges: null == ageRanges ? _self.ageRanges : ageRanges // ignore: cast_nullable_to_non_nullable
as List<String>,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as PriceBoundsModel?,
  ));
}
/// Create a copy of ProductFacetsModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PriceBoundsModelCopyWith<$Res>? get price {
    if (_self.price == null) {
    return null;
  }

  return $PriceBoundsModelCopyWith<$Res>(_self.price!, (value) {
    return _then(_self.copyWith(price: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProductFacetsModel].
extension ProductFacetsModelPatterns on ProductFacetsModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductFacetsModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductFacetsModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductFacetsModel value)  $default,){
final _that = this;
switch (_that) {
case _ProductFacetsModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductFacetsModel value)?  $default,){
final _that = this;
switch (_that) {
case _ProductFacetsModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<BrandModel> brands,  List<String> sizes,  List<ColorModel> colors,  List<String> fits,  List<String> seasons, @JsonKey(name: 'age_ranges')  List<String> ageRanges,  PriceBoundsModel? price)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductFacetsModel() when $default != null:
return $default(_that.brands,_that.sizes,_that.colors,_that.fits,_that.seasons,_that.ageRanges,_that.price);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<BrandModel> brands,  List<String> sizes,  List<ColorModel> colors,  List<String> fits,  List<String> seasons, @JsonKey(name: 'age_ranges')  List<String> ageRanges,  PriceBoundsModel? price)  $default,) {final _that = this;
switch (_that) {
case _ProductFacetsModel():
return $default(_that.brands,_that.sizes,_that.colors,_that.fits,_that.seasons,_that.ageRanges,_that.price);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<BrandModel> brands,  List<String> sizes,  List<ColorModel> colors,  List<String> fits,  List<String> seasons, @JsonKey(name: 'age_ranges')  List<String> ageRanges,  PriceBoundsModel? price)?  $default,) {final _that = this;
switch (_that) {
case _ProductFacetsModel() when $default != null:
return $default(_that.brands,_that.sizes,_that.colors,_that.fits,_that.seasons,_that.ageRanges,_that.price);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductFacetsModel extends ProductFacetsModel {
  const _ProductFacetsModel({final  List<BrandModel> brands = const <BrandModel>[], final  List<String> sizes = const <String>[], final  List<ColorModel> colors = const <ColorModel>[], final  List<String> fits = const <String>[], final  List<String> seasons = const <String>[], @JsonKey(name: 'age_ranges') final  List<String> ageRanges = const <String>[], this.price}): _brands = brands,_sizes = sizes,_colors = colors,_fits = fits,_seasons = seasons,_ageRanges = ageRanges,super._();
  factory _ProductFacetsModel.fromJson(Map<String, dynamic> json) => _$ProductFacetsModelFromJson(json);

 final  List<BrandModel> _brands;
@override@JsonKey() List<BrandModel> get brands {
  if (_brands is EqualUnmodifiableListView) return _brands;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_brands);
}

 final  List<String> _sizes;
@override@JsonKey() List<String> get sizes {
  if (_sizes is EqualUnmodifiableListView) return _sizes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sizes);
}

 final  List<ColorModel> _colors;
@override@JsonKey() List<ColorModel> get colors {
  if (_colors is EqualUnmodifiableListView) return _colors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_colors);
}

 final  List<String> _fits;
@override@JsonKey() List<String> get fits {
  if (_fits is EqualUnmodifiableListView) return _fits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fits);
}

 final  List<String> _seasons;
@override@JsonKey() List<String> get seasons {
  if (_seasons is EqualUnmodifiableListView) return _seasons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_seasons);
}

 final  List<String> _ageRanges;
@override@JsonKey(name: 'age_ranges') List<String> get ageRanges {
  if (_ageRanges is EqualUnmodifiableListView) return _ageRanges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ageRanges);
}

@override final  PriceBoundsModel? price;

/// Create a copy of ProductFacetsModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductFacetsModelCopyWith<_ProductFacetsModel> get copyWith => __$ProductFacetsModelCopyWithImpl<_ProductFacetsModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductFacetsModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductFacetsModel&&const DeepCollectionEquality().equals(other._brands, _brands)&&const DeepCollectionEquality().equals(other._sizes, _sizes)&&const DeepCollectionEquality().equals(other._colors, _colors)&&const DeepCollectionEquality().equals(other._fits, _fits)&&const DeepCollectionEquality().equals(other._seasons, _seasons)&&const DeepCollectionEquality().equals(other._ageRanges, _ageRanges)&&(identical(other.price, price) || other.price == price));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_brands),const DeepCollectionEquality().hash(_sizes),const DeepCollectionEquality().hash(_colors),const DeepCollectionEquality().hash(_fits),const DeepCollectionEquality().hash(_seasons),const DeepCollectionEquality().hash(_ageRanges),price);

@override
String toString() {
  return 'ProductFacetsModel(brands: $brands, sizes: $sizes, colors: $colors, fits: $fits, seasons: $seasons, ageRanges: $ageRanges, price: $price)';
}


}

/// @nodoc
abstract mixin class _$ProductFacetsModelCopyWith<$Res> implements $ProductFacetsModelCopyWith<$Res> {
  factory _$ProductFacetsModelCopyWith(_ProductFacetsModel value, $Res Function(_ProductFacetsModel) _then) = __$ProductFacetsModelCopyWithImpl;
@override @useResult
$Res call({
 List<BrandModel> brands, List<String> sizes, List<ColorModel> colors, List<String> fits, List<String> seasons,@JsonKey(name: 'age_ranges') List<String> ageRanges, PriceBoundsModel? price
});


@override $PriceBoundsModelCopyWith<$Res>? get price;

}
/// @nodoc
class __$ProductFacetsModelCopyWithImpl<$Res>
    implements _$ProductFacetsModelCopyWith<$Res> {
  __$ProductFacetsModelCopyWithImpl(this._self, this._then);

  final _ProductFacetsModel _self;
  final $Res Function(_ProductFacetsModel) _then;

/// Create a copy of ProductFacetsModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? brands = null,Object? sizes = null,Object? colors = null,Object? fits = null,Object? seasons = null,Object? ageRanges = null,Object? price = freezed,}) {
  return _then(_ProductFacetsModel(
brands: null == brands ? _self._brands : brands // ignore: cast_nullable_to_non_nullable
as List<BrandModel>,sizes: null == sizes ? _self._sizes : sizes // ignore: cast_nullable_to_non_nullable
as List<String>,colors: null == colors ? _self._colors : colors // ignore: cast_nullable_to_non_nullable
as List<ColorModel>,fits: null == fits ? _self._fits : fits // ignore: cast_nullable_to_non_nullable
as List<String>,seasons: null == seasons ? _self._seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<String>,ageRanges: null == ageRanges ? _self._ageRanges : ageRanges // ignore: cast_nullable_to_non_nullable
as List<String>,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as PriceBoundsModel?,
  ));
}

/// Create a copy of ProductFacetsModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PriceBoundsModelCopyWith<$Res>? get price {
    if (_self.price == null) {
    return null;
  }

  return $PriceBoundsModelCopyWith<$Res>(_self.price!, (value) {
    return _then(_self.copyWith(price: value));
  });
}
}


/// @nodoc
mixin _$SearchSuggestionsModel {

 List<ProductCardModel> get products; List<CategoryModel> get categories;
/// Create a copy of SearchSuggestionsModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchSuggestionsModelCopyWith<SearchSuggestionsModel> get copyWith => _$SearchSuggestionsModelCopyWithImpl<SearchSuggestionsModel>(this as SearchSuggestionsModel, _$identity);

  /// Serializes this SearchSuggestionsModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchSuggestionsModel&&const DeepCollectionEquality().equals(other.products, products)&&const DeepCollectionEquality().equals(other.categories, categories));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(products),const DeepCollectionEquality().hash(categories));

@override
String toString() {
  return 'SearchSuggestionsModel(products: $products, categories: $categories)';
}


}

/// @nodoc
abstract mixin class $SearchSuggestionsModelCopyWith<$Res>  {
  factory $SearchSuggestionsModelCopyWith(SearchSuggestionsModel value, $Res Function(SearchSuggestionsModel) _then) = _$SearchSuggestionsModelCopyWithImpl;
@useResult
$Res call({
 List<ProductCardModel> products, List<CategoryModel> categories
});




}
/// @nodoc
class _$SearchSuggestionsModelCopyWithImpl<$Res>
    implements $SearchSuggestionsModelCopyWith<$Res> {
  _$SearchSuggestionsModelCopyWithImpl(this._self, this._then);

  final SearchSuggestionsModel _self;
  final $Res Function(SearchSuggestionsModel) _then;

/// Create a copy of SearchSuggestionsModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? products = null,Object? categories = null,}) {
  return _then(_self.copyWith(
products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<ProductCardModel>,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<CategoryModel>,
  ));
}

}


/// Adds pattern-matching-related methods to [SearchSuggestionsModel].
extension SearchSuggestionsModelPatterns on SearchSuggestionsModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchSuggestionsModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchSuggestionsModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchSuggestionsModel value)  $default,){
final _that = this;
switch (_that) {
case _SearchSuggestionsModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchSuggestionsModel value)?  $default,){
final _that = this;
switch (_that) {
case _SearchSuggestionsModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ProductCardModel> products,  List<CategoryModel> categories)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchSuggestionsModel() when $default != null:
return $default(_that.products,_that.categories);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ProductCardModel> products,  List<CategoryModel> categories)  $default,) {final _that = this;
switch (_that) {
case _SearchSuggestionsModel():
return $default(_that.products,_that.categories);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ProductCardModel> products,  List<CategoryModel> categories)?  $default,) {final _that = this;
switch (_that) {
case _SearchSuggestionsModel() when $default != null:
return $default(_that.products,_that.categories);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SearchSuggestionsModel extends SearchSuggestionsModel {
  const _SearchSuggestionsModel({final  List<ProductCardModel> products = const <ProductCardModel>[], final  List<CategoryModel> categories = const <CategoryModel>[]}): _products = products,_categories = categories,super._();
  factory _SearchSuggestionsModel.fromJson(Map<String, dynamic> json) => _$SearchSuggestionsModelFromJson(json);

 final  List<ProductCardModel> _products;
@override@JsonKey() List<ProductCardModel> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

 final  List<CategoryModel> _categories;
@override@JsonKey() List<CategoryModel> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}


/// Create a copy of SearchSuggestionsModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchSuggestionsModelCopyWith<_SearchSuggestionsModel> get copyWith => __$SearchSuggestionsModelCopyWithImpl<_SearchSuggestionsModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SearchSuggestionsModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchSuggestionsModel&&const DeepCollectionEquality().equals(other._products, _products)&&const DeepCollectionEquality().equals(other._categories, _categories));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_products),const DeepCollectionEquality().hash(_categories));

@override
String toString() {
  return 'SearchSuggestionsModel(products: $products, categories: $categories)';
}


}

/// @nodoc
abstract mixin class _$SearchSuggestionsModelCopyWith<$Res> implements $SearchSuggestionsModelCopyWith<$Res> {
  factory _$SearchSuggestionsModelCopyWith(_SearchSuggestionsModel value, $Res Function(_SearchSuggestionsModel) _then) = __$SearchSuggestionsModelCopyWithImpl;
@override @useResult
$Res call({
 List<ProductCardModel> products, List<CategoryModel> categories
});




}
/// @nodoc
class __$SearchSuggestionsModelCopyWithImpl<$Res>
    implements _$SearchSuggestionsModelCopyWith<$Res> {
  __$SearchSuggestionsModelCopyWithImpl(this._self, this._then);

  final _SearchSuggestionsModel _self;
  final $Res Function(_SearchSuggestionsModel) _then;

/// Create a copy of SearchSuggestionsModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? products = null,Object? categories = null,}) {
  return _then(_SearchSuggestionsModel(
products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<ProductCardModel>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<CategoryModel>,
  ));
}


}

// dart format on
