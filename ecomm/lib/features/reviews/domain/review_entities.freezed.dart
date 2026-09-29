// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_entities.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Review {

 int get id; int get rating; String get title; String get comment; List<String> get images; String get authorName; bool get verifiedPurchase; bool get isMine; DateTime get createdAt;/// Renseignés uniquement pour l'avis du client connecté.
 ReviewStatus? get status; String get rejectionReason;
/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewCopyWith<Review> get copyWith => _$ReviewCopyWithImpl<Review>(this as Review, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Review&&(identical(other.id, id) || other.id == id)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.title, title) || other.title == title)&&(identical(other.comment, comment) || other.comment == comment)&&const DeepCollectionEquality().equals(other.images, images)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.verifiedPurchase, verifiedPurchase) || other.verifiedPurchase == verifiedPurchase)&&(identical(other.isMine, isMine) || other.isMine == isMine)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason));
}


@override
int get hashCode => Object.hash(runtimeType,id,rating,title,comment,const DeepCollectionEquality().hash(images),authorName,verifiedPurchase,isMine,createdAt,status,rejectionReason);

@override
String toString() {
  return 'Review(id: $id, rating: $rating, title: $title, comment: $comment, images: $images, authorName: $authorName, verifiedPurchase: $verifiedPurchase, isMine: $isMine, createdAt: $createdAt, status: $status, rejectionReason: $rejectionReason)';
}


}

/// @nodoc
abstract mixin class $ReviewCopyWith<$Res>  {
  factory $ReviewCopyWith(Review value, $Res Function(Review) _then) = _$ReviewCopyWithImpl;
@useResult
$Res call({
 int id, int rating, String title, String comment, List<String> images, String authorName, bool verifiedPurchase, bool isMine, DateTime createdAt, ReviewStatus? status, String rejectionReason
});




}
/// @nodoc
class _$ReviewCopyWithImpl<$Res>
    implements $ReviewCopyWith<$Res> {
  _$ReviewCopyWithImpl(this._self, this._then);

  final Review _self;
  final $Res Function(Review) _then;

/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? rating = null,Object? title = null,Object? comment = null,Object? images = null,Object? authorName = null,Object? verifiedPurchase = null,Object? isMine = null,Object? createdAt = null,Object? status = freezed,Object? rejectionReason = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,comment: null == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String,images: null == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<String>,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,verifiedPurchase: null == verifiedPurchase ? _self.verifiedPurchase : verifiedPurchase // ignore: cast_nullable_to_non_nullable
as bool,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReviewStatus?,rejectionReason: null == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Review].
extension ReviewPatterns on Review {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Review value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Review() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Review value)  $default,){
final _that = this;
switch (_that) {
case _Review():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Review value)?  $default,){
final _that = this;
switch (_that) {
case _Review() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int rating,  String title,  String comment,  List<String> images,  String authorName,  bool verifiedPurchase,  bool isMine,  DateTime createdAt,  ReviewStatus? status,  String rejectionReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Review() when $default != null:
return $default(_that.id,_that.rating,_that.title,_that.comment,_that.images,_that.authorName,_that.verifiedPurchase,_that.isMine,_that.createdAt,_that.status,_that.rejectionReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int rating,  String title,  String comment,  List<String> images,  String authorName,  bool verifiedPurchase,  bool isMine,  DateTime createdAt,  ReviewStatus? status,  String rejectionReason)  $default,) {final _that = this;
switch (_that) {
case _Review():
return $default(_that.id,_that.rating,_that.title,_that.comment,_that.images,_that.authorName,_that.verifiedPurchase,_that.isMine,_that.createdAt,_that.status,_that.rejectionReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int rating,  String title,  String comment,  List<String> images,  String authorName,  bool verifiedPurchase,  bool isMine,  DateTime createdAt,  ReviewStatus? status,  String rejectionReason)?  $default,) {final _that = this;
switch (_that) {
case _Review() when $default != null:
return $default(_that.id,_that.rating,_that.title,_that.comment,_that.images,_that.authorName,_that.verifiedPurchase,_that.isMine,_that.createdAt,_that.status,_that.rejectionReason);case _:
  return null;

}
}

}

/// @nodoc


class _Review implements Review {
  const _Review({required this.id, required this.rating, this.title = '', this.comment = '', final  List<String> images = const [], required this.authorName, this.verifiedPurchase = false, this.isMine = false, required this.createdAt, this.status, this.rejectionReason = ''}): _images = images;
  

@override final  int id;
@override final  int rating;
@override@JsonKey() final  String title;
@override@JsonKey() final  String comment;
 final  List<String> _images;
@override@JsonKey() List<String> get images {
  if (_images is EqualUnmodifiableListView) return _images;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_images);
}

@override final  String authorName;
@override@JsonKey() final  bool verifiedPurchase;
@override@JsonKey() final  bool isMine;
@override final  DateTime createdAt;
/// Renseignés uniquement pour l'avis du client connecté.
@override final  ReviewStatus? status;
@override@JsonKey() final  String rejectionReason;

/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewCopyWith<_Review> get copyWith => __$ReviewCopyWithImpl<_Review>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Review&&(identical(other.id, id) || other.id == id)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.title, title) || other.title == title)&&(identical(other.comment, comment) || other.comment == comment)&&const DeepCollectionEquality().equals(other._images, _images)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.verifiedPurchase, verifiedPurchase) || other.verifiedPurchase == verifiedPurchase)&&(identical(other.isMine, isMine) || other.isMine == isMine)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason));
}


@override
int get hashCode => Object.hash(runtimeType,id,rating,title,comment,const DeepCollectionEquality().hash(_images),authorName,verifiedPurchase,isMine,createdAt,status,rejectionReason);

@override
String toString() {
  return 'Review(id: $id, rating: $rating, title: $title, comment: $comment, images: $images, authorName: $authorName, verifiedPurchase: $verifiedPurchase, isMine: $isMine, createdAt: $createdAt, status: $status, rejectionReason: $rejectionReason)';
}


}

/// @nodoc
abstract mixin class _$ReviewCopyWith<$Res> implements $ReviewCopyWith<$Res> {
  factory _$ReviewCopyWith(_Review value, $Res Function(_Review) _then) = __$ReviewCopyWithImpl;
@override @useResult
$Res call({
 int id, int rating, String title, String comment, List<String> images, String authorName, bool verifiedPurchase, bool isMine, DateTime createdAt, ReviewStatus? status, String rejectionReason
});




}
/// @nodoc
class __$ReviewCopyWithImpl<$Res>
    implements _$ReviewCopyWith<$Res> {
  __$ReviewCopyWithImpl(this._self, this._then);

  final _Review _self;
  final $Res Function(_Review) _then;

/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? rating = null,Object? title = null,Object? comment = null,Object? images = null,Object? authorName = null,Object? verifiedPurchase = null,Object? isMine = null,Object? createdAt = null,Object? status = freezed,Object? rejectionReason = null,}) {
  return _then(_Review(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,comment: null == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String,images: null == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<String>,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,verifiedPurchase: null == verifiedPurchase ? _self.verifiedPurchase : verifiedPurchase // ignore: cast_nullable_to_non_nullable
as bool,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReviewStatus?,rejectionReason: null == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$RatingSummary {

 double get average; int get count;/// Nombre d'avis par note (clés 1 à 5).
 Map<int, int> get distribution;
/// Create a copy of RatingSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RatingSummaryCopyWith<RatingSummary> get copyWith => _$RatingSummaryCopyWithImpl<RatingSummary>(this as RatingSummary, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingSummary&&(identical(other.average, average) || other.average == average)&&(identical(other.count, count) || other.count == count)&&const DeepCollectionEquality().equals(other.distribution, distribution));
}


@override
int get hashCode => Object.hash(runtimeType,average,count,const DeepCollectionEquality().hash(distribution));

@override
String toString() {
  return 'RatingSummary(average: $average, count: $count, distribution: $distribution)';
}


}

/// @nodoc
abstract mixin class $RatingSummaryCopyWith<$Res>  {
  factory $RatingSummaryCopyWith(RatingSummary value, $Res Function(RatingSummary) _then) = _$RatingSummaryCopyWithImpl;
@useResult
$Res call({
 double average, int count, Map<int, int> distribution
});




}
/// @nodoc
class _$RatingSummaryCopyWithImpl<$Res>
    implements $RatingSummaryCopyWith<$Res> {
  _$RatingSummaryCopyWithImpl(this._self, this._then);

  final RatingSummary _self;
  final $Res Function(RatingSummary) _then;

/// Create a copy of RatingSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? average = null,Object? count = null,Object? distribution = null,}) {
  return _then(_self.copyWith(
average: null == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,distribution: null == distribution ? _self.distribution : distribution // ignore: cast_nullable_to_non_nullable
as Map<int, int>,
  ));
}

}


/// Adds pattern-matching-related methods to [RatingSummary].
extension RatingSummaryPatterns on RatingSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RatingSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RatingSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RatingSummary value)  $default,){
final _that = this;
switch (_that) {
case _RatingSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RatingSummary value)?  $default,){
final _that = this;
switch (_that) {
case _RatingSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double average,  int count,  Map<int, int> distribution)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RatingSummary() when $default != null:
return $default(_that.average,_that.count,_that.distribution);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double average,  int count,  Map<int, int> distribution)  $default,) {final _that = this;
switch (_that) {
case _RatingSummary():
return $default(_that.average,_that.count,_that.distribution);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double average,  int count,  Map<int, int> distribution)?  $default,) {final _that = this;
switch (_that) {
case _RatingSummary() when $default != null:
return $default(_that.average,_that.count,_that.distribution);case _:
  return null;

}
}

}

/// @nodoc


class _RatingSummary extends RatingSummary {
  const _RatingSummary({this.average = 0, this.count = 0, final  Map<int, int> distribution = const {}}): _distribution = distribution,super._();
  

@override@JsonKey() final  double average;
@override@JsonKey() final  int count;
/// Nombre d'avis par note (clés 1 à 5).
 final  Map<int, int> _distribution;
/// Nombre d'avis par note (clés 1 à 5).
@override@JsonKey() Map<int, int> get distribution {
  if (_distribution is EqualUnmodifiableMapView) return _distribution;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_distribution);
}


/// Create a copy of RatingSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RatingSummaryCopyWith<_RatingSummary> get copyWith => __$RatingSummaryCopyWithImpl<_RatingSummary>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RatingSummary&&(identical(other.average, average) || other.average == average)&&(identical(other.count, count) || other.count == count)&&const DeepCollectionEquality().equals(other._distribution, _distribution));
}


@override
int get hashCode => Object.hash(runtimeType,average,count,const DeepCollectionEquality().hash(_distribution));

@override
String toString() {
  return 'RatingSummary(average: $average, count: $count, distribution: $distribution)';
}


}

/// @nodoc
abstract mixin class _$RatingSummaryCopyWith<$Res> implements $RatingSummaryCopyWith<$Res> {
  factory _$RatingSummaryCopyWith(_RatingSummary value, $Res Function(_RatingSummary) _then) = __$RatingSummaryCopyWithImpl;
@override @useResult
$Res call({
 double average, int count, Map<int, int> distribution
});




}
/// @nodoc
class __$RatingSummaryCopyWithImpl<$Res>
    implements _$RatingSummaryCopyWith<$Res> {
  __$RatingSummaryCopyWithImpl(this._self, this._then);

  final _RatingSummary _self;
  final $Res Function(_RatingSummary) _then;

/// Create a copy of RatingSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? average = null,Object? count = null,Object? distribution = null,}) {
  return _then(_RatingSummary(
average: null == average ? _self.average : average // ignore: cast_nullable_to_non_nullable
as double,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,distribution: null == distribution ? _self._distribution : distribution // ignore: cast_nullable_to_non_nullable
as Map<int, int>,
  ));
}


}

/// @nodoc
mixin _$ReviewPage {

 List<Review> get items; int get page; int get total; RatingSummary get summary;/// Avis du client connecté (quel que soit son statut).
 Review? get mine; bool get canReview;
/// Create a copy of ReviewPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewPageCopyWith<ReviewPage> get copyWith => _$ReviewPageCopyWithImpl<ReviewPage>(this as ReviewPage, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewPage&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.page, page) || other.page == page)&&(identical(other.total, total) || other.total == total)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.mine, mine) || other.mine == mine)&&(identical(other.canReview, canReview) || other.canReview == canReview));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),page,total,summary,mine,canReview);

@override
String toString() {
  return 'ReviewPage(items: $items, page: $page, total: $total, summary: $summary, mine: $mine, canReview: $canReview)';
}


}

/// @nodoc
abstract mixin class $ReviewPageCopyWith<$Res>  {
  factory $ReviewPageCopyWith(ReviewPage value, $Res Function(ReviewPage) _then) = _$ReviewPageCopyWithImpl;
@useResult
$Res call({
 List<Review> items, int page, int total, RatingSummary summary, Review? mine, bool canReview
});


$RatingSummaryCopyWith<$Res> get summary;$ReviewCopyWith<$Res>? get mine;

}
/// @nodoc
class _$ReviewPageCopyWithImpl<$Res>
    implements $ReviewPageCopyWith<$Res> {
  _$ReviewPageCopyWithImpl(this._self, this._then);

  final ReviewPage _self;
  final $Res Function(ReviewPage) _then;

/// Create a copy of ReviewPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? page = null,Object? total = null,Object? summary = null,Object? mine = freezed,Object? canReview = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<Review>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as RatingSummary,mine: freezed == mine ? _self.mine : mine // ignore: cast_nullable_to_non_nullable
as Review?,canReview: null == canReview ? _self.canReview : canReview // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ReviewPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RatingSummaryCopyWith<$Res> get summary {
  
  return $RatingSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of ReviewPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewCopyWith<$Res>? get mine {
    if (_self.mine == null) {
    return null;
  }

  return $ReviewCopyWith<$Res>(_self.mine!, (value) {
    return _then(_self.copyWith(mine: value));
  });
}
}


/// Adds pattern-matching-related methods to [ReviewPage].
extension ReviewPagePatterns on ReviewPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewPage value)  $default,){
final _that = this;
switch (_that) {
case _ReviewPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewPage value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Review> items,  int page,  int total,  RatingSummary summary,  Review? mine,  bool canReview)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewPage() when $default != null:
return $default(_that.items,_that.page,_that.total,_that.summary,_that.mine,_that.canReview);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Review> items,  int page,  int total,  RatingSummary summary,  Review? mine,  bool canReview)  $default,) {final _that = this;
switch (_that) {
case _ReviewPage():
return $default(_that.items,_that.page,_that.total,_that.summary,_that.mine,_that.canReview);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Review> items,  int page,  int total,  RatingSummary summary,  Review? mine,  bool canReview)?  $default,) {final _that = this;
switch (_that) {
case _ReviewPage() when $default != null:
return $default(_that.items,_that.page,_that.total,_that.summary,_that.mine,_that.canReview);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewPage extends ReviewPage {
  const _ReviewPage({final  List<Review> items = const [], this.page = 1, this.total = 0, this.summary = const RatingSummary(), this.mine, this.canReview = false}): _items = items,super._();
  

 final  List<Review> _items;
@override@JsonKey() List<Review> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey() final  int page;
@override@JsonKey() final  int total;
@override@JsonKey() final  RatingSummary summary;
/// Avis du client connecté (quel que soit son statut).
@override final  Review? mine;
@override@JsonKey() final  bool canReview;

/// Create a copy of ReviewPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewPageCopyWith<_ReviewPage> get copyWith => __$ReviewPageCopyWithImpl<_ReviewPage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewPage&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.page, page) || other.page == page)&&(identical(other.total, total) || other.total == total)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.mine, mine) || other.mine == mine)&&(identical(other.canReview, canReview) || other.canReview == canReview));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),page,total,summary,mine,canReview);

@override
String toString() {
  return 'ReviewPage(items: $items, page: $page, total: $total, summary: $summary, mine: $mine, canReview: $canReview)';
}


}

/// @nodoc
abstract mixin class _$ReviewPageCopyWith<$Res> implements $ReviewPageCopyWith<$Res> {
  factory _$ReviewPageCopyWith(_ReviewPage value, $Res Function(_ReviewPage) _then) = __$ReviewPageCopyWithImpl;
@override @useResult
$Res call({
 List<Review> items, int page, int total, RatingSummary summary, Review? mine, bool canReview
});


@override $RatingSummaryCopyWith<$Res> get summary;@override $ReviewCopyWith<$Res>? get mine;

}
/// @nodoc
class __$ReviewPageCopyWithImpl<$Res>
    implements _$ReviewPageCopyWith<$Res> {
  __$ReviewPageCopyWithImpl(this._self, this._then);

  final _ReviewPage _self;
  final $Res Function(_ReviewPage) _then;

/// Create a copy of ReviewPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? page = null,Object? total = null,Object? summary = null,Object? mine = freezed,Object? canReview = null,}) {
  return _then(_ReviewPage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Review>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as RatingSummary,mine: freezed == mine ? _self.mine : mine // ignore: cast_nullable_to_non_nullable
as Review?,canReview: null == canReview ? _self.canReview : canReview // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ReviewPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RatingSummaryCopyWith<$Res> get summary {
  
  return $RatingSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of ReviewPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReviewCopyWith<$Res>? get mine {
    if (_self.mine == null) {
    return null;
  }

  return $ReviewCopyWith<$Res>(_self.mine!, (value) {
    return _then(_self.copyWith(mine: value));
  });
}
}

/// @nodoc
mixin _$ReviewQuery {

 String get productId; ReviewSort get sort;/// Note exacte (1–5) ; `null` = toutes.
 int? get rating; bool get withPhotos;
/// Create a copy of ReviewQuery
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewQueryCopyWith<ReviewQuery> get copyWith => _$ReviewQueryCopyWithImpl<ReviewQuery>(this as ReviewQuery, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewQuery&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.withPhotos, withPhotos) || other.withPhotos == withPhotos));
}


@override
int get hashCode => Object.hash(runtimeType,productId,sort,rating,withPhotos);

@override
String toString() {
  return 'ReviewQuery(productId: $productId, sort: $sort, rating: $rating, withPhotos: $withPhotos)';
}


}

/// @nodoc
abstract mixin class $ReviewQueryCopyWith<$Res>  {
  factory $ReviewQueryCopyWith(ReviewQuery value, $Res Function(ReviewQuery) _then) = _$ReviewQueryCopyWithImpl;
@useResult
$Res call({
 String productId, ReviewSort sort, int? rating, bool withPhotos
});




}
/// @nodoc
class _$ReviewQueryCopyWithImpl<$Res>
    implements $ReviewQueryCopyWith<$Res> {
  _$ReviewQueryCopyWithImpl(this._self, this._then);

  final ReviewQuery _self;
  final $Res Function(ReviewQuery) _then;

/// Create a copy of ReviewQuery
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? sort = null,Object? rating = freezed,Object? withPhotos = null,}) {
  return _then(_self.copyWith(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as ReviewSort,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int?,withPhotos: null == withPhotos ? _self.withPhotos : withPhotos // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewQuery].
extension ReviewQueryPatterns on ReviewQuery {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewQuery value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewQuery() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewQuery value)  $default,){
final _that = this;
switch (_that) {
case _ReviewQuery():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewQuery value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewQuery() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String productId,  ReviewSort sort,  int? rating,  bool withPhotos)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewQuery() when $default != null:
return $default(_that.productId,_that.sort,_that.rating,_that.withPhotos);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String productId,  ReviewSort sort,  int? rating,  bool withPhotos)  $default,) {final _that = this;
switch (_that) {
case _ReviewQuery():
return $default(_that.productId,_that.sort,_that.rating,_that.withPhotos);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String productId,  ReviewSort sort,  int? rating,  bool withPhotos)?  $default,) {final _that = this;
switch (_that) {
case _ReviewQuery() when $default != null:
return $default(_that.productId,_that.sort,_that.rating,_that.withPhotos);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewQuery implements ReviewQuery {
  const _ReviewQuery({required this.productId, this.sort = ReviewSort.newest, this.rating, this.withPhotos = false});
  

@override final  String productId;
@override@JsonKey() final  ReviewSort sort;
/// Note exacte (1–5) ; `null` = toutes.
@override final  int? rating;
@override@JsonKey() final  bool withPhotos;

/// Create a copy of ReviewQuery
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewQueryCopyWith<_ReviewQuery> get copyWith => __$ReviewQueryCopyWithImpl<_ReviewQuery>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewQuery&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.withPhotos, withPhotos) || other.withPhotos == withPhotos));
}


@override
int get hashCode => Object.hash(runtimeType,productId,sort,rating,withPhotos);

@override
String toString() {
  return 'ReviewQuery(productId: $productId, sort: $sort, rating: $rating, withPhotos: $withPhotos)';
}


}

/// @nodoc
abstract mixin class _$ReviewQueryCopyWith<$Res> implements $ReviewQueryCopyWith<$Res> {
  factory _$ReviewQueryCopyWith(_ReviewQuery value, $Res Function(_ReviewQuery) _then) = __$ReviewQueryCopyWithImpl;
@override @useResult
$Res call({
 String productId, ReviewSort sort, int? rating, bool withPhotos
});




}
/// @nodoc
class __$ReviewQueryCopyWithImpl<$Res>
    implements _$ReviewQueryCopyWith<$Res> {
  __$ReviewQueryCopyWithImpl(this._self, this._then);

  final _ReviewQuery _self;
  final $Res Function(_ReviewQuery) _then;

/// Create a copy of ReviewQuery
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? sort = null,Object? rating = freezed,Object? withPhotos = null,}) {
  return _then(_ReviewQuery(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as ReviewSort,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int?,withPhotos: null == withPhotos ? _self.withPhotos : withPhotos // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ReviewDraft {

 int get rating; String get title; String get comment;/// Commande livrée d'origine (facultative : l'API prend la dernière).
 String? get orderId;/// Nouvelles photos ; en modification, remplacent les existantes.
 List<ReviewPhoto> get photos;/// Modification : retirer les photos existantes sans en ajouter.
 bool get removePhotos;
/// Create a copy of ReviewDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewDraftCopyWith<ReviewDraft> get copyWith => _$ReviewDraftCopyWithImpl<ReviewDraft>(this as ReviewDraft, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewDraft&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.title, title) || other.title == title)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&const DeepCollectionEquality().equals(other.photos, photos)&&(identical(other.removePhotos, removePhotos) || other.removePhotos == removePhotos));
}


@override
int get hashCode => Object.hash(runtimeType,rating,title,comment,orderId,const DeepCollectionEquality().hash(photos),removePhotos);

@override
String toString() {
  return 'ReviewDraft(rating: $rating, title: $title, comment: $comment, orderId: $orderId, photos: $photos, removePhotos: $removePhotos)';
}


}

/// @nodoc
abstract mixin class $ReviewDraftCopyWith<$Res>  {
  factory $ReviewDraftCopyWith(ReviewDraft value, $Res Function(ReviewDraft) _then) = _$ReviewDraftCopyWithImpl;
@useResult
$Res call({
 int rating, String title, String comment, String? orderId, List<ReviewPhoto> photos, bool removePhotos
});




}
/// @nodoc
class _$ReviewDraftCopyWithImpl<$Res>
    implements $ReviewDraftCopyWith<$Res> {
  _$ReviewDraftCopyWithImpl(this._self, this._then);

  final ReviewDraft _self;
  final $Res Function(ReviewDraft) _then;

/// Create a copy of ReviewDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rating = null,Object? title = null,Object? comment = null,Object? orderId = freezed,Object? photos = null,Object? removePhotos = null,}) {
  return _then(_self.copyWith(
rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,comment: null == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String,orderId: freezed == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String?,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<ReviewPhoto>,removePhotos: null == removePhotos ? _self.removePhotos : removePhotos // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewDraft].
extension ReviewDraftPatterns on ReviewDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewDraft value)  $default,){
final _that = this;
switch (_that) {
case _ReviewDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int rating,  String title,  String comment,  String? orderId,  List<ReviewPhoto> photos,  bool removePhotos)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewDraft() when $default != null:
return $default(_that.rating,_that.title,_that.comment,_that.orderId,_that.photos,_that.removePhotos);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int rating,  String title,  String comment,  String? orderId,  List<ReviewPhoto> photos,  bool removePhotos)  $default,) {final _that = this;
switch (_that) {
case _ReviewDraft():
return $default(_that.rating,_that.title,_that.comment,_that.orderId,_that.photos,_that.removePhotos);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int rating,  String title,  String comment,  String? orderId,  List<ReviewPhoto> photos,  bool removePhotos)?  $default,) {final _that = this;
switch (_that) {
case _ReviewDraft() when $default != null:
return $default(_that.rating,_that.title,_that.comment,_that.orderId,_that.photos,_that.removePhotos);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewDraft implements ReviewDraft {
  const _ReviewDraft({required this.rating, this.title = '', this.comment = '', this.orderId, final  List<ReviewPhoto> photos = const [], this.removePhotos = false}): _photos = photos;
  

@override final  int rating;
@override@JsonKey() final  String title;
@override@JsonKey() final  String comment;
/// Commande livrée d'origine (facultative : l'API prend la dernière).
@override final  String? orderId;
/// Nouvelles photos ; en modification, remplacent les existantes.
 final  List<ReviewPhoto> _photos;
/// Nouvelles photos ; en modification, remplacent les existantes.
@override@JsonKey() List<ReviewPhoto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

/// Modification : retirer les photos existantes sans en ajouter.
@override@JsonKey() final  bool removePhotos;

/// Create a copy of ReviewDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewDraftCopyWith<_ReviewDraft> get copyWith => __$ReviewDraftCopyWithImpl<_ReviewDraft>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewDraft&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.title, title) || other.title == title)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&const DeepCollectionEquality().equals(other._photos, _photos)&&(identical(other.removePhotos, removePhotos) || other.removePhotos == removePhotos));
}


@override
int get hashCode => Object.hash(runtimeType,rating,title,comment,orderId,const DeepCollectionEquality().hash(_photos),removePhotos);

@override
String toString() {
  return 'ReviewDraft(rating: $rating, title: $title, comment: $comment, orderId: $orderId, photos: $photos, removePhotos: $removePhotos)';
}


}

/// @nodoc
abstract mixin class _$ReviewDraftCopyWith<$Res> implements $ReviewDraftCopyWith<$Res> {
  factory _$ReviewDraftCopyWith(_ReviewDraft value, $Res Function(_ReviewDraft) _then) = __$ReviewDraftCopyWithImpl;
@override @useResult
$Res call({
 int rating, String title, String comment, String? orderId, List<ReviewPhoto> photos, bool removePhotos
});




}
/// @nodoc
class __$ReviewDraftCopyWithImpl<$Res>
    implements _$ReviewDraftCopyWith<$Res> {
  __$ReviewDraftCopyWithImpl(this._self, this._then);

  final _ReviewDraft _self;
  final $Res Function(_ReviewDraft) _then;

/// Create a copy of ReviewDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rating = null,Object? title = null,Object? comment = null,Object? orderId = freezed,Object? photos = null,Object? removePhotos = null,}) {
  return _then(_ReviewDraft(
rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,comment: null == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String,orderId: freezed == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String?,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<ReviewPhoto>,removePhotos: null == removePhotos ? _self.removePhotos : removePhotos // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
