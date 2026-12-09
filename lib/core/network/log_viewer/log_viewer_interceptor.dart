import 'package:dio/dio.dart';

import 'log_viewer_payload.dart';

typedef SendLog = Future<void> Function(Uri endpoint, Map<String, Object?> log);

/// Sends every request, response and error to the Log Viewer desktop app
/// while an endpoint is set.
///
/// Must be added right after `AuthInterceptor`, so the log shows the headers
/// that are really sent. A request replayed after a token refresh keeps the
/// id of the original request, because the replay copies `extra`.
class LogViewerInterceptor extends Interceptor {
  LogViewerInterceptor({
    required this._endpoint,
    required this._send,
    required this._nextId,
  });

  static const _idKey = 'logViewerId';

  final Uri? Function() _endpoint;
  final SendLog _send;
  final int Function() _nextId;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final endpoint = _endpoint();
    if (endpoint != null) {
      _post(endpoint, requestLog(_idOf(options), options));
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<Object?> response,
    ResponseInterceptorHandler handler,
  ) {
    final endpoint = _endpoint();
    if (endpoint != null) {
      _post(endpoint, responseLog(_idOf(response.requestOptions), response));
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final endpoint = _endpoint();
    if (endpoint != null) {
      _post(endpoint, errorLog(_idOf(err.requestOptions), err));
    }
    handler.next(err);
  }

  Object _idOf(RequestOptions options) => options.extra[_idKey] ??= _nextId();

  // Not awaited and errors dropped: a Log Viewer that is down or slow must
  // never delay or fail the real request.
  void _post(Uri endpoint, Map<String, Object?> log) =>
      Future.sync(() => _send(endpoint, log)).ignore();
}
