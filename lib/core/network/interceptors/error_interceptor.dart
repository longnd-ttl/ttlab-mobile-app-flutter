import 'package:dio/dio.dart';

import '../../utils/app_logger.dart';
import '../api_exception.dart';

/// Logs every failed request exactly once, then attaches the [ApiException]
/// that `ApiClient` throws.
///
/// Must be the last interceptor. Only the method and path are logged, never
/// headers, query or body, which may carry tokens or personal data.
class ErrorInterceptor extends Interceptor {
  static const _tag = 'Network';

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final exception = ApiException.fromDio(err);
    final request = err.requestOptions;
    final summary = '${request.method} ${request.path} failed: $exception';
    switch (exception) {
      case ApiException(type: ApiErrorType.cancelled):
        break;
      case ApiException(statusCode: final int status)
          when status >= 400 && status < 500:
        AppLogger.w(_tag, summary);
      default:
        AppLogger.e(_tag, summary, exception, err.stackTrace);
    }
    handler.reject(err.copyWith(error: exception));
  }
}
