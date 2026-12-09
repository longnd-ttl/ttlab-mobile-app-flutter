import 'package:dio/dio.dart';

import 'api_exception.dart';
import 'interceptors/auth_interceptor.dart';

/// The only way the `data` layer talks to the server.
///
/// Every method returns the `data` field of the server's
/// `{code, message, data}` envelope (the whole body when there is no
/// envelope), and throws only [ApiException]. Pass `auth: false` for
/// endpoints called before login, so no access token is attached.
class ApiClient {
  const ApiClient(this._dio);

  final Dio _dio;

  Future<Object?> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool auth = true,
    CancelToken? cancelToken,
  }) => _send(
    () => _dio.get<Object?>(
      path,
      queryParameters: queryParameters,
      options: _options(auth),
      cancelToken: cancelToken,
    ),
  );

  Future<Object?> post(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    bool auth = true,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) => _send(
    () => _dio.post<Object?>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: _options(auth),
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
    ),
  );

  Future<Object?> put(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    bool auth = true,
    CancelToken? cancelToken,
  }) => _send(
    () => _dio.put<Object?>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: _options(auth),
      cancelToken: cancelToken,
    ),
  );

  Future<Object?> patch(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    bool auth = true,
    CancelToken? cancelToken,
  }) => _send(
    () => _dio.patch<Object?>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: _options(auth),
      cancelToken: cancelToken,
    ),
  );

  Future<Object?> delete(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    bool auth = true,
    CancelToken? cancelToken,
  }) => _send(
    () => _dio.delete<Object?>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: _options(auth),
      cancelToken: cancelToken,
    ),
  );

  Options? _options(bool auth) =>
      auth ? null : Options(extra: {AuthInterceptor.skipAuthKey: true});

  Future<Object?> _send(Future<Response<Object?>> Function() send) async {
    try {
      final body = (await send()).data;
      return body is Map<String, dynamic> && body.containsKey('data')
          ? body['data']
          : body;
    } on DioException catch (e) {
      final error = e.error;
      Error.throwWithStackTrace(
        error is ApiException ? error : ApiException.fromDio(e),
        e.stackTrace,
      );
    }
  }
}
