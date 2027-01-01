// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'drink_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DrinkEntry {

 int get id; int get amountMl; DateTime get createdAt; DrinkKind get kind;
/// Create a copy of DrinkEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DrinkEntryCopyWith<DrinkEntry> get copyWith => _$DrinkEntryCopyWithImpl<DrinkEntry>(this as DrinkEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DrinkEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DrinkEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.amountMl, _this.amountMl) || other.amountMl == _this.amountMl)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.kind, _this.kind) || other.kind == _this.kind));
}


@override
int get hashCode {
  final _this = this as DrinkEntry;
  return Object.hash(runtimeType,_this.id,_this.amountMl,_this.createdAt,_this.kind);
}

@override
String toString() {
  final _this = this as DrinkEntry;
  return 'DrinkEntry(id: ${_this.id}, amountMl: ${_this.amountMl}, createdAt: ${_this.createdAt}, kind: ${_this.kind})';
}


}

/// @nodoc
abstract mixin class $DrinkEntryCopyWith<$Res>  {
  factory $DrinkEntryCopyWith(DrinkEntry value, $Res Function(DrinkEntry) _then) = _$DrinkEntryCopyWithImpl;
@useResult
$Res call({
 int id, int amountMl, DateTime createdAt, DrinkKind kind
});




}
/// @nodoc
class _$DrinkEntryCopyWithImpl<$Res>
    implements $DrinkEntryCopyWith<$Res> {
  _$DrinkEntryCopyWithImpl(this._self, this._then);

  final DrinkEntry _self;
  final $Res Function(DrinkEntry) _then;

/// Create a copy of DrinkEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? amountMl = null,Object? createdAt = null,Object? kind = null,}) {
  return _then(DrinkEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,amountMl: null == amountMl ? _self.amountMl : amountMl // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as DrinkKind,
  ));
}

}


/// Adds pattern-matching-related methods to [DrinkEntry].
extension DrinkEntryPatterns on DrinkEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DrinkEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DrinkEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DrinkEntry value)  $default,){
final _that = this;
switch (_that) {
case _DrinkEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DrinkEntry value)?  $default,){
final _that = this;
switch (_that) {
case _DrinkEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int amountMl,  DateTime createdAt,  DrinkKind kind)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DrinkEntry() when $default != null:
return $default(_that.id,_that.amountMl,_that.createdAt,_that.kind);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int amountMl,  DateTime createdAt,  DrinkKind kind)  $default,) {final _that = this;
switch (_that) {
case _DrinkEntry():
return $default(_that.id,_that.amountMl,_that.createdAt,_that.kind);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int amountMl,  DateTime createdAt,  DrinkKind kind)?  $default,) {final _that = this;
switch (_that) {
case _DrinkEntry() when $default != null:
return $default(_that.id,_that.amountMl,_that.createdAt,_that.kind);case _:
  return null;

}
}

}

/// @nodoc


class _DrinkEntry implements DrinkEntry {
  const _DrinkEntry({required this.id, required this.amountMl, required this.createdAt, this.kind = DrinkKind.water});
  

@override final  int id;
@override final  int amountMl;
@override final  DateTime createdAt;
@override@JsonKey() final  DrinkKind kind;

/// Create a copy of DrinkEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DrinkEntryCopyWith<_DrinkEntry> get copyWith => __$DrinkEntryCopyWithImpl<_DrinkEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DrinkEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.amountMl, amountMl) || other.amountMl == amountMl)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.kind, kind) || other.kind == kind));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,amountMl,createdAt,kind);
}

@override
String toString() {
    return 'DrinkEntry(id: $id, amountMl: $amountMl, createdAt: $createdAt, kind: $kind)';
}


}

/// @nodoc
abstract mixin class _$DrinkEntryCopyWith<$Res> implements $DrinkEntryCopyWith<$Res> {
  factory _$DrinkEntryCopyWith(_DrinkEntry value, $Res Function(_DrinkEntry) _then) = __$DrinkEntryCopyWithImpl;
@override @useResult
$Res call({
 int id, int amountMl, DateTime createdAt, DrinkKind kind
});




}
/// @nodoc
class __$DrinkEntryCopyWithImpl<$Res>
    implements _$DrinkEntryCopyWith<$Res> {
  __$DrinkEntryCopyWithImpl(this._self, this._then);

  final _DrinkEntry _self;
  final $Res Function(_DrinkEntry) _then;

/// Create a copy of DrinkEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? amountMl = null,Object? createdAt = null,Object? kind = null,}) {
  return _then(_DrinkEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,amountMl: null == amountMl ? _self.amountMl : amountMl // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as DrinkKind,
  ));
}


}

// dart format on
