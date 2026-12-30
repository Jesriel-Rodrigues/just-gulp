// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reminder_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReminderSettings {

 bool get enabled; int get startMinutes; int get endMinutes; int get intervalMinutes; int get summaryMinutes;/// No more reminders on a day whose goal was met.
 bool get stopAtGoal;/// No reminder right after a drink.
 bool get skipAfterDrink;/// No reminders before this time, when set.
 DateTime? get pausedUntil;/// Null until the person chooses one, for the one the app starts with.
 int? get chosenAmountMl; int? get chosenGoalMl;/// Only decides the amounts not chosen. It is not stored with the rest.
 Measure get measure;
/// Create a copy of ReminderSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReminderSettingsCopyWith<ReminderSettings> get copyWith => _$ReminderSettingsCopyWithImpl<ReminderSettings>(this as ReminderSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReminderSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReminderSettings&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.startMinutes, _this.startMinutes) || other.startMinutes == _this.startMinutes)&&(identical(other.endMinutes, _this.endMinutes) || other.endMinutes == _this.endMinutes)&&(identical(other.intervalMinutes, _this.intervalMinutes) || other.intervalMinutes == _this.intervalMinutes)&&(identical(other.summaryMinutes, _this.summaryMinutes) || other.summaryMinutes == _this.summaryMinutes)&&(identical(other.stopAtGoal, _this.stopAtGoal) || other.stopAtGoal == _this.stopAtGoal)&&(identical(other.skipAfterDrink, _this.skipAfterDrink) || other.skipAfterDrink == _this.skipAfterDrink)&&(identical(other.pausedUntil, _this.pausedUntil) || other.pausedUntil == _this.pausedUntil)&&(identical(other.chosenAmountMl, _this.chosenAmountMl) || other.chosenAmountMl == _this.chosenAmountMl)&&(identical(other.chosenGoalMl, _this.chosenGoalMl) || other.chosenGoalMl == _this.chosenGoalMl)&&(identical(other.measure, _this.measure) || other.measure == _this.measure));
}


@override
int get hashCode {
  final _this = this as ReminderSettings;
  return Object.hash(runtimeType,_this.enabled,_this.startMinutes,_this.endMinutes,_this.intervalMinutes,_this.summaryMinutes,_this.stopAtGoal,_this.skipAfterDrink,_this.pausedUntil,_this.chosenAmountMl,_this.chosenGoalMl,_this.measure);
}

@override
String toString() {
  final _this = this as ReminderSettings;
  return 'ReminderSettings(enabled: ${_this.enabled}, startMinutes: ${_this.startMinutes}, endMinutes: ${_this.endMinutes}, intervalMinutes: ${_this.intervalMinutes}, summaryMinutes: ${_this.summaryMinutes}, stopAtGoal: ${_this.stopAtGoal}, skipAfterDrink: ${_this.skipAfterDrink}, pausedUntil: ${_this.pausedUntil}, chosenAmountMl: ${_this.chosenAmountMl}, chosenGoalMl: ${_this.chosenGoalMl}, measure: ${_this.measure})';
}


}

/// @nodoc
abstract mixin class $ReminderSettingsCopyWith<$Res>  {
  factory $ReminderSettingsCopyWith(ReminderSettings value, $Res Function(ReminderSettings) _then) = _$ReminderSettingsCopyWithImpl;
@useResult
$Res call({
 bool enabled, int startMinutes, int endMinutes, int intervalMinutes, int summaryMinutes, bool stopAtGoal, bool skipAfterDrink, DateTime? pausedUntil, int? chosenAmountMl, int? chosenGoalMl, Measure measure
});




}
/// @nodoc
class _$ReminderSettingsCopyWithImpl<$Res>
    implements $ReminderSettingsCopyWith<$Res> {
  _$ReminderSettingsCopyWithImpl(this._self, this._then);

  final ReminderSettings _self;
  final $Res Function(ReminderSettings) _then;

/// Create a copy of ReminderSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? startMinutes = null,Object? endMinutes = null,Object? intervalMinutes = null,Object? summaryMinutes = null,Object? stopAtGoal = null,Object? skipAfterDrink = null,Object? pausedUntil = freezed,Object? chosenAmountMl = freezed,Object? chosenGoalMl = freezed,Object? measure = null,}) {
  return _then(ReminderSettings(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,startMinutes: null == startMinutes ? _self.startMinutes : startMinutes // ignore: cast_nullable_to_non_nullable
as int,endMinutes: null == endMinutes ? _self.endMinutes : endMinutes // ignore: cast_nullable_to_non_nullable
as int,intervalMinutes: null == intervalMinutes ? _self.intervalMinutes : intervalMinutes // ignore: cast_nullable_to_non_nullable
as int,summaryMinutes: null == summaryMinutes ? _self.summaryMinutes : summaryMinutes // ignore: cast_nullable_to_non_nullable
as int,stopAtGoal: null == stopAtGoal ? _self.stopAtGoal : stopAtGoal // ignore: cast_nullable_to_non_nullable
as bool,skipAfterDrink: null == skipAfterDrink ? _self.skipAfterDrink : skipAfterDrink // ignore: cast_nullable_to_non_nullable
as bool,pausedUntil: freezed == pausedUntil ? _self.pausedUntil : pausedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,chosenAmountMl: freezed == chosenAmountMl ? _self.chosenAmountMl : chosenAmountMl // ignore: cast_nullable_to_non_nullable
as int?,chosenGoalMl: freezed == chosenGoalMl ? _self.chosenGoalMl : chosenGoalMl // ignore: cast_nullable_to_non_nullable
as int?,measure: null == measure ? _self.measure : measure // ignore: cast_nullable_to_non_nullable
as Measure,
  ));
}

}


/// Adds pattern-matching-related methods to [ReminderSettings].
extension ReminderSettingsPatterns on ReminderSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReminderSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReminderSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReminderSettings value)  $default,){
final _that = this;
switch (_that) {
case _ReminderSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReminderSettings value)?  $default,){
final _that = this;
switch (_that) {
case _ReminderSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  int startMinutes,  int endMinutes,  int intervalMinutes,  int summaryMinutes,  bool stopAtGoal,  bool skipAfterDrink,  DateTime? pausedUntil,  int? chosenAmountMl,  int? chosenGoalMl,  Measure measure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReminderSettings() when $default != null:
return $default(_that.enabled,_that.startMinutes,_that.endMinutes,_that.intervalMinutes,_that.summaryMinutes,_that.stopAtGoal,_that.skipAfterDrink,_that.pausedUntil,_that.chosenAmountMl,_that.chosenGoalMl,_that.measure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  int startMinutes,  int endMinutes,  int intervalMinutes,  int summaryMinutes,  bool stopAtGoal,  bool skipAfterDrink,  DateTime? pausedUntil,  int? chosenAmountMl,  int? chosenGoalMl,  Measure measure)  $default,) {final _that = this;
switch (_that) {
case _ReminderSettings():
return $default(_that.enabled,_that.startMinutes,_that.endMinutes,_that.intervalMinutes,_that.summaryMinutes,_that.stopAtGoal,_that.skipAfterDrink,_that.pausedUntil,_that.chosenAmountMl,_that.chosenGoalMl,_that.measure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  int startMinutes,  int endMinutes,  int intervalMinutes,  int summaryMinutes,  bool stopAtGoal,  bool skipAfterDrink,  DateTime? pausedUntil,  int? chosenAmountMl,  int? chosenGoalMl,  Measure measure)?  $default,) {final _that = this;
switch (_that) {
case _ReminderSettings() when $default != null:
return $default(_that.enabled,_that.startMinutes,_that.endMinutes,_that.intervalMinutes,_that.summaryMinutes,_that.stopAtGoal,_that.skipAfterDrink,_that.pausedUntil,_that.chosenAmountMl,_that.chosenGoalMl,_that.measure);case _:
  return null;

}
}

}

/// @nodoc


class _ReminderSettings extends ReminderSettings {
  const _ReminderSettings({this.enabled = true, this.startMinutes = 480, this.endMinutes = 1320, this.intervalMinutes = 60, this.summaryMinutes = 1260, this.stopAtGoal = true, this.skipAfterDrink = true, this.pausedUntil, this.chosenAmountMl, this.chosenGoalMl, this.measure = Measure.metric}): super._();
  

@override@JsonKey() final  bool enabled;
@override@JsonKey() final  int startMinutes;
@override@JsonKey() final  int endMinutes;
@override@JsonKey() final  int intervalMinutes;
@override@JsonKey() final  int summaryMinutes;
/// No more reminders on a day whose goal was met.
@override@JsonKey() final  bool stopAtGoal;
/// No reminder right after a drink.
@override@JsonKey() final  bool skipAfterDrink;
/// No reminders before this time, when set.
@override final  DateTime? pausedUntil;
/// Null until the person chooses one, for the one the app starts with.
@override final  int? chosenAmountMl;
@override final  int? chosenGoalMl;
/// Only decides the amounts not chosen. It is not stored with the rest.
@override@JsonKey() final  Measure measure;

/// Create a copy of ReminderSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReminderSettingsCopyWith<_ReminderSettings> get copyWith => __$ReminderSettingsCopyWithImpl<_ReminderSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReminderSettings&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.startMinutes, startMinutes) || other.startMinutes == startMinutes)&&(identical(other.endMinutes, endMinutes) || other.endMinutes == endMinutes)&&(identical(other.intervalMinutes, intervalMinutes) || other.intervalMinutes == intervalMinutes)&&(identical(other.summaryMinutes, summaryMinutes) || other.summaryMinutes == summaryMinutes)&&(identical(other.stopAtGoal, stopAtGoal) || other.stopAtGoal == stopAtGoal)&&(identical(other.skipAfterDrink, skipAfterDrink) || other.skipAfterDrink == skipAfterDrink)&&(identical(other.pausedUntil, pausedUntil) || other.pausedUntil == pausedUntil)&&(identical(other.chosenAmountMl, chosenAmountMl) || other.chosenAmountMl == chosenAmountMl)&&(identical(other.chosenGoalMl, chosenGoalMl) || other.chosenGoalMl == chosenGoalMl)&&(identical(other.measure, measure) || other.measure == measure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,enabled,startMinutes,endMinutes,intervalMinutes,summaryMinutes,stopAtGoal,skipAfterDrink,pausedUntil,chosenAmountMl,chosenGoalMl,measure);
}

@override
String toString() {
    return 'ReminderSettings(enabled: $enabled, startMinutes: $startMinutes, endMinutes: $endMinutes, intervalMinutes: $intervalMinutes, summaryMinutes: $summaryMinutes, stopAtGoal: $stopAtGoal, skipAfterDrink: $skipAfterDrink, pausedUntil: $pausedUntil, chosenAmountMl: $chosenAmountMl, chosenGoalMl: $chosenGoalMl, measure: $measure)';
}


}

/// @nodoc
abstract mixin class _$ReminderSettingsCopyWith<$Res> implements $ReminderSettingsCopyWith<$Res> {
  factory _$ReminderSettingsCopyWith(_ReminderSettings value, $Res Function(_ReminderSettings) _then) = __$ReminderSettingsCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, int startMinutes, int endMinutes, int intervalMinutes, int summaryMinutes, bool stopAtGoal, bool skipAfterDrink, DateTime? pausedUntil, int? chosenAmountMl, int? chosenGoalMl, Measure measure
});




}
/// @nodoc
class __$ReminderSettingsCopyWithImpl<$Res>
    implements _$ReminderSettingsCopyWith<$Res> {
  __$ReminderSettingsCopyWithImpl(this._self, this._then);

  final _ReminderSettings _self;
  final $Res Function(_ReminderSettings) _then;

/// Create a copy of ReminderSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? startMinutes = null,Object? endMinutes = null,Object? intervalMinutes = null,Object? summaryMinutes = null,Object? stopAtGoal = null,Object? skipAfterDrink = null,Object? pausedUntil = freezed,Object? chosenAmountMl = freezed,Object? chosenGoalMl = freezed,Object? measure = null,}) {
  return _then(_ReminderSettings(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,startMinutes: null == startMinutes ? _self.startMinutes : startMinutes // ignore: cast_nullable_to_non_nullable
as int,endMinutes: null == endMinutes ? _self.endMinutes : endMinutes // ignore: cast_nullable_to_non_nullable
as int,intervalMinutes: null == intervalMinutes ? _self.intervalMinutes : intervalMinutes // ignore: cast_nullable_to_non_nullable
as int,summaryMinutes: null == summaryMinutes ? _self.summaryMinutes : summaryMinutes // ignore: cast_nullable_to_non_nullable
as int,stopAtGoal: null == stopAtGoal ? _self.stopAtGoal : stopAtGoal // ignore: cast_nullable_to_non_nullable
as bool,skipAfterDrink: null == skipAfterDrink ? _self.skipAfterDrink : skipAfterDrink // ignore: cast_nullable_to_non_nullable
as bool,pausedUntil: freezed == pausedUntil ? _self.pausedUntil : pausedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,chosenAmountMl: freezed == chosenAmountMl ? _self.chosenAmountMl : chosenAmountMl // ignore: cast_nullable_to_non_nullable
as int?,chosenGoalMl: freezed == chosenGoalMl ? _self.chosenGoalMl : chosenGoalMl // ignore: cast_nullable_to_non_nullable
as int?,measure: null == measure ? _self.measure : measure // ignore: cast_nullable_to_non_nullable
as Measure,
  ));
}


}

// dart format on
