import 'package:dio/dio.dart';

import 'api_log_body.dart';
import 'api_log_entry.dart';

/// Records every finished API call, successful or not, for the in-app API log.
///
/// Must be added before `AuthInterceptor`, so a 401 is recorded before the
/// request is replayed with a new token. The log still shows the headers
/// really sent, because `AuthInterceptor` adds them to the same options.
class ApiLogInterceptor extends Interceptor {
  ApiLogInterceptor({required this._record, required this._clock});

  static const _startedAtKey = 'apiLogStartedAt';

  final void Function(ApiLogEntry entry) _record;
  final DateTime Function() _clock;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Set on every pass: a replayed request copies the extra of the original.
    options.extra[_startedAtKey] = _clock();
    handler.next(options);
  }

  @override
  void onResponse(
    Response<Object?> response,
    ResponseInterceptorHandler handler,
  ) {
    _add(
      response.requestOptions,
      statusCode: response.statusCode,
      responseData: response.data,
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final message = err.message;
    _add(
      err.requestOptions,
      statusCode: err.response?.statusCode,
      responseData: err.response?.data,
      errorMessage: message == null
          ? err.type.name
          : '${err.type.name}: $message',
    );
    handler.next(err);
  }

  void _add(
    RequestOptions options, {
    required int? statusCode,
    required Object? responseData,
    String? errorMessage,
  }) {
    final finishedAt = _clock();
    final startedAt = options.extra[_startedAtKey] as DateTime? ?? finishedAt;
    _record(
      ApiLogEntry(
        method: options.method,
        uri: options.uri,
        startedAt: startedAt,
        duration: finishedAt.difference(startedAt),
        statusCode: statusCode,
        requestHeaders: Map.of(options.headers),
        requestBody: formatLogBody(options.data),
        responseBody: formatLogBody(responseData),
        errorMessage: errorMessage,
      ),
    );
  }
}
