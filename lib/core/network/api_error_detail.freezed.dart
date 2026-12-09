// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'api_error_detail.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ApiErrorDetail {

 String? get key; int? get errorCode; String? get message; String? get errorKey; String? get errorMessage; Object? get value; Object? get errorFieldValues;
/// Create a copy of ApiErrorDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApiErrorDetailCopyWith<ApiErrorDetail> get copyWith => _$ApiErrorDetailCopyWithImpl<ApiErrorDetail>(this as ApiErrorDetail, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ApiErrorDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApiErrorDetail&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.errorCode, _this.errorCode) || other.errorCode == _this.errorCode)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.errorKey, _this.errorKey) || other.errorKey == _this.errorKey)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage)&&const DeepCollectionEquality().equals(other.value, _this.value)&&const DeepCollectionEquality().equals(other.errorFieldValues, _this.errorFieldValues));
}


@override
int get hashCode {
  final _this = this as ApiErrorDetail;
  return Object.hash(runtimeType,_this.key,_this.errorCode,_this.message,_this.errorKey,_this.errorMessage,const DeepCollectionEquality().hash(_this.value),const DeepCollectionEquality().hash(_this.errorFieldValues));
}

@override
String toString() {
  final _this = this as ApiErrorDetail;
  return 'ApiErrorDetail(key: ${_this.key}, errorCode: ${_this.errorCode}, message: ${_this.message}, errorKey: ${_this.errorKey}, errorMessage: ${_this.errorMessage}, value: ${_this.value}, errorFieldValues: ${_this.errorFieldValues})';
}


}

/// @nodoc
abstract mixin class $ApiErrorDetailCopyWith<$Res>  {
  factory $ApiErrorDetailCopyWith(ApiErrorDetail value, $Res Function(ApiErrorDetail) _then) = _$ApiErrorDetailCopyWithImpl;
@useResult
$Res call({
 String? key, int? errorCode, String? message, String? errorKey, String? errorMessage, Object? value, Object? errorFieldValues
});




}
/// @nodoc
class _$ApiErrorDetailCopyWithImpl<$Res>
    implements $ApiErrorDetailCopyWith<$Res> {
  _$ApiErrorDetailCopyWithImpl(this._self, this._then);

  final ApiErrorDetail _self;
  final $Res Function(ApiErrorDetail) _then;

/// Create a copy of ApiErrorDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = freezed,Object? errorCode = freezed,Object? message = freezed,Object? errorKey = freezed,Object? errorMessage = freezed,Object? value = freezed,Object? errorFieldValues = freezed,}) {
  return _then(ApiErrorDetail(
key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as int?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,errorKey: freezed == errorKey ? _self.errorKey : errorKey // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,value: freezed == value ? _self.value : value ,errorFieldValues: freezed == errorFieldValues ? _self.errorFieldValues : errorFieldValues ,
  ));
}

}


/// Adds pattern-matching-related methods to [ApiErrorDetail].
extension ApiErrorDetailPatterns on ApiErrorDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApiErrorDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApiErrorDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApiErrorDetail value)  $default,){
final _that = this;
switch (_that) {
case _ApiErrorDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApiErrorDetail value)?  $default,){
final _that = this;
switch (_that) {
case _ApiErrorDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? key,  int? errorCode,  String? message,  String? errorKey,  String? errorMessage,  Object? value,  Object? errorFieldValues)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApiErrorDetail() when $default != null:
return $default(_that.key,_that.errorCode,_that.message,_that.errorKey,_that.errorMessage,_that.value,_that.errorFieldValues);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? key,  int? errorCode,  String? message,  String? errorKey,  String? errorMessage,  Object? value,  Object? errorFieldValues)  $default,) {final _that = this;
switch (_that) {
case _ApiErrorDetail():
return $default(_that.key,_that.errorCode,_that.message,_that.errorKey,_that.errorMessage,_that.value,_that.errorFieldValues);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? key,  int? errorCode,  String? message,  String? errorKey,  String? errorMessage,  Object? value,  Object? errorFieldValues)?  $default,) {final _that = this;
switch (_that) {
case _ApiErrorDetail() when $default != null:
return $default(_that.key,_that.errorCode,_that.message,_that.errorKey,_that.errorMessage,_that.value,_that.errorFieldValues);case _:
  return null;

}
}

}

/// @nodoc


class _ApiErrorDetail implements ApiErrorDetail {
  const _ApiErrorDetail({this.key, this.errorCode, this.message, this.errorKey, this.errorMessage, this.value, this.errorFieldValues});
  

@override final  String? key;
@override final  int? errorCode;
@override final  String? message;
@override final  String? errorKey;
@override final  String? errorMessage;
@override final  Object? value;
@override final  Object? errorFieldValues;

/// Create a copy of ApiErrorDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApiErrorDetailCopyWith<_ApiErrorDetail> get copyWith => __$ApiErrorDetailCopyWithImpl<_ApiErrorDetail>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApiErrorDetail&&(identical(other.key, key) || other.key == key)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.message, message) || other.message == message)&&(identical(other.errorKey, errorKey) || other.errorKey == errorKey)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&const DeepCollectionEquality().equals(other.value, value)&&const DeepCollectionEquality().equals(other.errorFieldValues, errorFieldValues));
}


@override
int get hashCode {
    return Object.hash(runtimeType,key,errorCode,message,errorKey,errorMessage,const DeepCollectionEquality().hash(value),const DeepCollectionEquality().hash(errorFieldValues));
}

@override
String toString() {
    return 'ApiErrorDetail(key: $key, errorCode: $errorCode, message: $message, errorKey: $errorKey, errorMessage: $errorMessage, value: $value, errorFieldValues: $errorFieldValues)';
}


}

/// @nodoc
abstract mixin class _$ApiErrorDetailCopyWith<$Res> implements $ApiErrorDetailCopyWith<$Res> {
  factory _$ApiErrorDetailCopyWith(_ApiErrorDetail value, $Res Function(_ApiErrorDetail) _then) = __$ApiErrorDetailCopyWithImpl;
@override @useResult
$Res call({
 String? key, int? errorCode, String? message, String? errorKey, String? errorMessage, Object? value, Object? errorFieldValues
});




}
/// @nodoc
class __$ApiErrorDetailCopyWithImpl<$Res>
    implements _$ApiErrorDetailCopyWith<$Res> {
  __$ApiErrorDetailCopyWithImpl(this._self, this._then);

  final _ApiErrorDetail _self;
  final $Res Function(_ApiErrorDetail) _then;

/// Create a copy of ApiErrorDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = freezed,Object? errorCode = freezed,Object? message = freezed,Object? errorKey = freezed,Object? errorMessage = freezed,Object? value = freezed,Object? errorFieldValues = freezed,}) {
  return _then(_ApiErrorDetail(
key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as int?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,errorKey: freezed == errorKey ? _self.errorKey : errorKey // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,value: freezed == value ? _self.value : value ,errorFieldValues: freezed == errorFieldValues ? _self.errorFieldValues : errorFieldValues ,
  ));
}


}

// dart format on
