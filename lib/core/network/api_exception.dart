import 'package:dio/dio.dart';

import 'api_error_detail.dart';

enum ApiErrorType {
  /// The request never fully reached the server, so it had no side effect.
  timeout,

  /// The server accepted the request but did not answer in time. Its side
  /// effect (a payment, a post) may already have happened, so the UI must not
  /// tell the user that nothing was done.
  receiveTimeout,
  noConnection,
  cancelled,

  /// The server answered with a non-2xx status; see [ApiException.statusCode]
  /// and [ApiException.errors].
  badResponse,
  unknown,
}

/// The only error type the `data` layer lets through. Every [DioException] is
/// turned into one by `ApiClient`.
class ApiException implements Exception {
  const ApiException({
    required this.type,
    this.statusCode,
    this.code,
    this.message,
    this.errors = const [],
    this.cause,
  });

  /// Reads the server's error body `{code, message, errors: [...]}` when there
  /// is one. Never throws.
  factory ApiException.fromDio(DioException e) {
    final statusCode = e.response?.statusCode;
    return switch (e.type) {
      DioExceptionType.connectionTimeout || DioExceptionType.sendTimeout =>
        const ApiException(type: ApiErrorType.timeout),
      DioExceptionType.receiveTimeout => const ApiException(
        type: ApiErrorType.receiveTimeout,
      ),
      DioExceptionType.connectionError => const ApiException(
        type: ApiErrorType.noConnection,
      ),
      DioExceptionType.cancel => const ApiException(
        type: ApiErrorType.cancelled,
      ),
      DioExceptionType.badResponse => ApiException._fromBody(
        statusCode,
        e.response?.data,
      ),
      DioExceptionType.badCertificate ||
      DioExceptionType.transformTimeout ||
      DioExceptionType.unknown => ApiException(
        type: ApiErrorType.unknown,
        statusCode: statusCode,
        cause: e.error,
      ),
    };
  }

  factory ApiException._fromBody(int? statusCode, Object? body) {
    if (body is! Map<String, dynamic>) {
      return ApiException(
        type: ApiErrorType.badResponse,
        statusCode: statusCode,
        message: body is String ? body : null,
      );
    }
    final errors = body['errors'];
    final code = body['code'];
    final message = body['message'];
    return ApiException(
      type: ApiErrorType.badResponse,
      statusCode: statusCode,
      code: code is int ? code : null,
      message: message is String ? message : null,
      errors: errors is List
          ? errors
                .whereType<Map<String, dynamic>>()
                .map(ApiErrorDetail.fromServer)
                .toList()
          : const [],
    );
  }

  final ApiErrorType type;
  final int? statusCode;

  /// `code` from the server's error body; usually the same as [statusCode].
  final int? code;

  /// The server's own text, for logs only. The UI shows a localized message
  /// chosen from [type] and [errors].
  final String? message;
  final List<ApiErrorDetail> errors;

  /// The error behind an [ApiErrorType.unknown], such as a `FormatException`
  /// from a malformed body or a `HandshakeException`, kept for the logs.
  final Object? cause;

  /// Whether sending the same request again later may succeed: a timeout, no
  /// connection, or a 5xx. A 4xx or a business error fails the same way every
  /// time.
  bool get isTransient => switch (type) {
    ApiErrorType.timeout ||
    ApiErrorType.receiveTimeout ||
    ApiErrorType.noConnection => true,
    ApiErrorType.badResponse => (statusCode ?? 0) >= 500,
    ApiErrorType.cancelled || ApiErrorType.unknown => false,
  };

  bool hasErrorKey(String errorKey) =>
      errors.any((e) => e.errorKey == errorKey);

  @override
  String toString() {
    final keys = errors.map((e) => e.errorKey).nonNulls.join(', ');
    // Only the type of the cause: a FormatException carries part of the body.
    return 'ApiException(${type.name}, status: $statusCode, code: $code'
        '${keys.isEmpty ? '' : ', errorKeys: [$keys]'}'
        '${cause == null ? '' : ', cause: ${cause.runtimeType}'})';
  }
}
