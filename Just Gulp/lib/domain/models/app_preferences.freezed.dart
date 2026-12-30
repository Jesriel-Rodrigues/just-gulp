// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_preferences.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppPreferences {

 AppTheme get theme; LanguageChoice get language; MeasureChoice get measure;/// The measure in use when the amounts were last saved.
 Measure get amountsIn;/// Amounts of the buttons on the today screen, from small to large.
 List<int> get quickAmounts;/// Whether the first steps were already shown.
 bool get welcomeDone;/// Whether drinks are also sent to Health Connect.
 bool get healthConnect;
/// Create a copy of AppPreferences
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppPreferencesCopyWith<AppPreferences> get copyWith => _$AppPreferencesCopyWithImpl<AppPreferences>(this as AppPreferences, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppPreferences;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppPreferences&&(identical(other.theme, _this.theme) || other.theme == _this.theme)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.measure, _this.measure) || other.measure == _this.measure)&&(identical(other.amountsIn, _this.amountsIn) || other.amountsIn == _this.amountsIn)&&const DeepCollectionEquality().equals(other.quickAmounts, _this.quickAmounts)&&(identical(other.welcomeDone, _this.welcomeDone) || other.welcomeDone == _this.welcomeDone)&&(identical(other.healthConnect, _this.healthConnect) || other.healthConnect == _this.healthConnect));
}


@override
int get hashCode {
  final _this = this as AppPreferences;
  return Object.hash(runtimeType,_this.theme,_this.language,_this.measure,_this.amountsIn,const DeepCollectionEquality().hash(_this.quickAmounts),_this.welcomeDone,_this.healthConnect);
}

@override
String toString() {
  final _this = this as AppPreferences;
  return 'AppPreferences(theme: ${_this.theme}, language: ${_this.language}, measure: ${_this.measure}, amountsIn: ${_this.amountsIn}, quickAmounts: ${_this.quickAmounts}, welcomeDone: ${_this.welcomeDone}, healthConnect: ${_this.healthConnect})';
}


}

/// @nodoc
abstract mixin class $AppPreferencesCopyWith<$Res>  {
  factory $AppPreferencesCopyWith(AppPreferences value, $Res Function(AppPreferences) _then) = _$AppPreferencesCopyWithImpl;
@useResult
$Res call({
 AppTheme theme, LanguageChoice language, MeasureChoice measure, Measure amountsIn, List<int> quickAmounts, bool welcomeDone, bool healthConnect
});




}
/// @nodoc
class _$AppPreferencesCopyWithImpl<$Res>
    implements $AppPreferencesCopyWith<$Res> {
  _$AppPreferencesCopyWithImpl(this._self, this._then);

  final AppPreferences _self;
  final $Res Function(AppPreferences) _then;

/// Create a copy of AppPreferences
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? theme = null,Object? language = null,Object? measure = null,Object? amountsIn = null,Object? quickAmounts = null,Object? welcomeDone = null,Object? healthConnect = null,}) {
  return _then(AppPreferences(
theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as AppTheme,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as LanguageChoice,measure: null == measure ? _self.measure : measure // ignore: cast_nullable_to_non_nullable
as MeasureChoice,amountsIn: null == amountsIn ? _self.amountsIn : amountsIn // ignore: cast_nullable_to_non_nullable
as Measure,quickAmounts: null == quickAmounts ? _self.quickAmounts : quickAmounts // ignore: cast_nullable_to_non_nullable
as List<int>,welcomeDone: null == welcomeDone ? _self.welcomeDone : welcomeDone // ignore: cast_nullable_to_non_nullable
as bool,healthConnect: null == healthConnect ? _self.healthConnect : healthConnect // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AppPreferences].
extension AppPreferencesPatterns on AppPreferences {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppPreferences value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppPreferences() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppPreferences value)  $default,){
final _that = this;
switch (_that) {
case _AppPreferences():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppPreferences value)?  $default,){
final _that = this;
switch (_that) {
case _AppPreferences() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppTheme theme,  LanguageChoice language,  MeasureChoice measure,  Measure amountsIn,  List<int> quickAmounts,  bool welcomeDone,  bool healthConnect)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppPreferences() when $default != null:
return $default(_that.theme,_that.language,_that.measure,_that.amountsIn,_that.quickAmounts,_that.welcomeDone,_that.healthConnect);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppTheme theme,  LanguageChoice language,  MeasureChoice measure,  Measure amountsIn,  List<int> quickAmounts,  bool welcomeDone,  bool healthConnect)  $default,) {final _that = this;
switch (_that) {
case _AppPreferences():
return $default(_that.theme,_that.language,_that.measure,_that.amountsIn,_that.quickAmounts,_that.welcomeDone,_that.healthConnect);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppTheme theme,  LanguageChoice language,  MeasureChoice measure,  Measure amountsIn,  List<int> quickAmounts,  bool welcomeDone,  bool healthConnect)?  $default,) {final _that = this;
switch (_that) {
case _AppPreferences() when $default != null:
return $default(_that.theme,_that.language,_that.measure,_that.amountsIn,_that.quickAmounts,_that.welcomeDone,_that.healthConnect);case _:
  return null;

}
}

}

/// @nodoc


class _AppPreferences implements AppPreferences {
  const _AppPreferences({this.theme = AppTheme.system, this.language = LanguageChoice.system, this.measure = MeasureChoice.automatic, this.amountsIn = Measure.metric,  List<int> quickAmounts = const [200, 300, 500], this.welcomeDone = false, this.healthConnect = false}): _quickAmounts = quickAmounts;
  

@override@JsonKey() final  AppTheme theme;
@override@JsonKey() final  LanguageChoice language;
@override@JsonKey() final  MeasureChoice measure;
/// The measure in use when the amounts were last saved.
@override@JsonKey() final  Measure amountsIn;
/// Amounts of the buttons on the today screen, from small to large.
 final  List<int> _quickAmounts;
/// Amounts of the buttons on the today screen, from small to large.
@override@JsonKey() List<int> get quickAmounts {
  if (_quickAmounts is EqualUnmodifiableListView) return _quickAmounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_quickAmounts);
}

/// Whether the first steps were already shown.
@override@JsonKey() final  bool welcomeDone;
/// Whether drinks are also sent to Health Connect.
@override@JsonKey() final  bool healthConnect;

/// Create a copy of AppPreferences
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppPreferencesCopyWith<_AppPreferences> get copyWith => __$AppPreferencesCopyWithImpl<_AppPreferences>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppPreferences&&(identical(other.theme, theme) || other.theme == theme)&&(identical(other.language, language) || other.language == language)&&(identical(other.measure, measure) || other.measure == measure)&&(identical(other.amountsIn, amountsIn) || other.amountsIn == amountsIn)&&const DeepCollectionEquality().equals(other.quickAmounts, _quickAmounts)&&(identical(other.welcomeDone, welcomeDone) || other.welcomeDone == welcomeDone)&&(identical(other.healthConnect, healthConnect) || other.healthConnect == healthConnect));
}


@override
int get hashCode {
    return Object.hash(runtimeType,theme,language,measure,amountsIn,const DeepCollectionEquality().hash(_quickAmounts),welcomeDone,healthConnect);
}

@override
String toString() {
    return 'AppPreferences(theme: $theme, language: $language, measure: $measure, amountsIn: $amountsIn, quickAmounts: $quickAmounts, welcomeDone: $welcomeDone, healthConnect: $healthConnect)';
}


}

/// @nodoc
abstract mixin class _$AppPreferencesCopyWith<$Res> implements $AppPreferencesCopyWith<$Res> {
  factory _$AppPreferencesCopyWith(_AppPreferences value, $Res Function(_AppPreferences) _then) = __$AppPreferencesCopyWithImpl;
@override @useResult
$Res call({
 AppTheme theme, LanguageChoice language, MeasureChoice measure, Measure amountsIn, List<int> quickAmounts, bool welcomeDone, bool healthConnect
});




}
/// @nodoc
class __$AppPreferencesCopyWithImpl<$Res>
    implements _$AppPreferencesCopyWith<$Res> {
  __$AppPreferencesCopyWithImpl(this._self, this._then);

  final _AppPreferences _self;
  final $Res Function(_AppPreferences) _then;

/// Create a copy of AppPreferences
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? theme = null,Object? language = null,Object? measure = null,Object? amountsIn = null,Object? quickAmounts = null,Object? welcomeDone = null,Object? healthConnect = null,}) {
  return _then(_AppPreferences(
theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as AppTheme,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as LanguageChoice,measure: null == measure ? _self.measure : measure // ignore: cast_nullable_to_non_nullable
as MeasureChoice,amountsIn: null == amountsIn ? _self.amountsIn : amountsIn // ignore: cast_nullable_to_non_nullable
as Measure,quickAmounts: null == quickAmounts ? _self._quickAmounts : quickAmounts // ignore: cast_nullable_to_non_nullable
as List<int>,welcomeDone: null == welcomeDone ? _self.welcomeDone : welcomeDone // ignore: cast_nullable_to_non_nullable
as bool,healthConnect: null == healthConnect ? _self.healthConnect : healthConnect // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
