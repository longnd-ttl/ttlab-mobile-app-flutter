import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_error_detail.freezed.dart';

/// One entry of the `errors` array in the server's error body.
///
/// [errorKey] (e.g. `auth.error.expiredCode`) is what the app branches on and
/// maps to a localized message; [message] is the server's own text and is
/// never shown to the user as is.
@freezed
abstract class ApiErrorDetail with _$ApiErrorDetail {
  const factory ApiErrorDetail({
    String? key,
    int? errorCode,
    String? message,
    String? errorKey,
    String? errorMessage,
    Object? value,
    Object? errorFieldValues,
  }) = _ApiErrorDetail;

  /// Never throws: it runs while a failed request is being turned into an
  /// [ApiException], so a field of an unexpected type is dropped instead of
  /// hiding the original error.
  factory ApiErrorDetail.fromServer(Map<String, dynamic> json) =>
      ApiErrorDetail(
        key: _asString(json['key']),
        errorCode: _asInt(json['errorCode']),
        message: _asString(json['message']),
        errorKey: _asString(json['errorKey']),
        errorMessage: _asString(json['errorMessage']),
        value: json['value'],
        errorFieldValues: json['errorFieldValues'],
      );
}

String? _asString(Object? value) => value is String ? value : null;

int? _asInt(Object? value) => switch (value) {
  final int v => v,
  final String v => int.tryParse(v),
  _ => null,
};
