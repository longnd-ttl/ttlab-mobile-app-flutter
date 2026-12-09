import 'package:dio/dio.dart';

import '../../utils/app_logger.dart';
import '../auth/auth_tokens.dart';
import '../auth/token_storage.dart';

typedef RefreshTokens = Future<AuthTokens> Function(String refreshToken);
typedef ReplayRequest = Future<Response<Object?>> Function(RequestOptions);

enum _RefreshResult { refreshed, rejected, failed }

/// Attaches the access token and keeps it valid.
///
/// - Refreshes the token before a request when it expires within 30 s.
/// - On a 401 for the token it sent, refreshes once and replays the request
///   once. Concurrent 401s share one refresh call.
/// - When the server rejects the refresh token (401/403), clears the stored
///   tokens and calls `onSessionExpired`. A refresh that fails for any other
///   reason, including a response it cannot read, keeps the session and lets
///   the original 401 through.
/// - When the stored tokens cannot be read (an entry the Keystore can no
///   longer decrypt), clears them, calls `onSessionExpired` and sends the
///   request without a token.
///
/// Must be added before `ErrorInterceptor`, so a 401 it recovers from is never
/// logged as a failure.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._storage,
    required this._refreshTokens,
    required this._replay,
    required this._onSessionExpired,
    required this._clock,
  });

  static const skipAuthKey = 'skipAuth';
  static const _replayedKey = 'replayedAfterRefresh';
  static const _tag = 'Auth';

  final TokenStorage _storage;
  final RefreshTokens _refreshTokens;
  final ReplayRequest _replay;
  final void Function() _onSessionExpired;
  final DateTime Function() _clock;

  Future<_RefreshResult>? _inFlightRefresh;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuthKey] == true) return handler.next(options);
    try {
      var tokens = await _readTokens();
      if (tokens != null && tokens.expiresSoon(_clock())) {
        await _refresh();
        tokens = await _readTokens();
      }
      if (tokens != null) {
        options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
      }
      handler.next(options);
    } catch (error, stackTrace) {
      // An exception escaping an async interceptor leaves the request hanging
      // forever, so it is turned into a failed request instead.
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          stackTrace: stackTrace,
        ),
        true,
      );
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final sentToken = _sentToken(options);
    if (err.response?.statusCode != 401 ||
        sentToken == null ||
        options.extra[_replayedKey] == true) {
      return handler.next(err);
    }
    try {
      final current = await _readTokens();
      final alreadyRefreshed =
          current != null && current.accessToken != sentToken;
      final canReplay =
          alreadyRefreshed || await _refresh() == _RefreshResult.refreshed;
      if (!canReplay || options.data is FormData) return handler.next(err);

      final Response<Object?> response;
      try {
        response = await _replay(
          options.copyWith(extra: {...options.extra, _replayedKey: true}),
        );
      } on DioException catch (replayError) {
        // The replayed request went through the whole interceptor chain, so
        // its error is already logged and converted.
        if (replayError.response?.statusCode == 401) await _endSession();
        return handler.reject(replayError);
      }
      // token-retry: the real response of the request replayed with the new token
      handler.resolve(response);
    } catch (error, stackTrace) {
      AppLogger.e(
        _tag,
        'could not replay ${options.method} ${options.path} after a 401, '
        'passing the 401 on',
        error,
        stackTrace,
      );
      handler.next(err);
    }
  }

  String? _sentToken(RequestOptions options) {
    final header = options.headers['Authorization'];
    return header is String && header.startsWith('Bearer ')
        ? header.substring('Bearer '.length)
        : null;
  }

  Future<_RefreshResult> _refresh() => _inFlightRefresh ??= _doRefresh()
      .whenComplete(() => _inFlightRefresh = null);

  Future<AuthTokens?> _readTokens() async {
    try {
      return await _storage.read();
    } catch (error, stackTrace) {
      AppLogger.e(
        _tag,
        'stored tokens are unreadable, ending the session',
        error,
        stackTrace,
      );
      await _endSession();
      return null;
    }
  }

  Future<_RefreshResult> _doRefresh() async {
    final tokens = await _readTokens();
    if (tokens == null) return _RefreshResult.rejected;
    try {
      await _storage.save(await _refreshTokens(tokens.refreshToken));
      return _RefreshResult.refreshed;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401 || status == 403) {
        AppLogger.w(
          _tag,
          'refresh token rejected with $status, ending the session',
        );
        await _endSession();
        return _RefreshResult.rejected;
      }
      AppLogger.w(
        _tag,
        'token refresh failed with ${e.type.name}, keeping the session',
      );
      return _RefreshResult.failed;
    } catch (error, stackTrace) {
      AppLogger.e(
        _tag,
        'token refresh response is unreadable, keeping the session',
        error,
        stackTrace,
      );
      return _RefreshResult.failed;
    }
  }

  Future<void> _endSession() async {
    await _storage.clear();
    _onSessionExpired();
  }
}
