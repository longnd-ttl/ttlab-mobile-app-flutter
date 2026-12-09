import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../config/app_config.dart';
import 'api_client.dart';
import 'auth/session_expiry_controller.dart';
import 'auth/token_refresher.dart';
import 'auth/token_storage.dart';
import 'client_headers.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/error_interceptor.dart';
import 'interceptors/time_zone_interceptor.dart';
import 'log_viewer/api_log_providers.dart';
import 'log_viewer/log_viewer_providers.dart';

part 'network_providers.g.dart';

// The providers below are kept alive: one Dio, one token store and one
// in-flight token refresh must be shared by the whole app.

@Riverpod(keepAlive: true)
TokenStorage tokenStorage(Ref ref) =>
    SecureTokenStorage(const FlutterSecureStorage());

@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final options = BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: AppConfig.connectTimeout,
    receiveTimeout: AppConfig.receiveTimeout,
    headers: clientHeaders(
      platform: defaultTargetPlatform,
      appVersion: AppConfig.appVersion,
    ),
  );
  final hasLogViewer = AppConfig.environment.hasLogViewer;
  final apiLog = hasLogViewer ? ref.watch(apiLogInterceptorProvider) : null;
  final logViewer = hasLogViewer
      ? ref.watch(logViewerInterceptorProvider)
      : null;
  final timeZone = TimeZoneInterceptor(
    timeZoneOffset: () => DateTime.now().timeZoneOffset,
  );
  final refreshDio = Dio(options)
    ..interceptors.addAll([timeZone, ?apiLog, ?logViewer]);
  final dio = Dio(options);
  dio.interceptors.addAll([
    timeZone,
    ?apiLog,
    AuthInterceptor(
      storage: ref.watch(tokenStorageProvider),
      refreshTokens: TokenRefresher(
        refreshDio,
        path: AppConfig.refreshTokenPath,
        clock: DateTime.now,
      ).refresh,
      replay: dio.fetch,
      onSessionExpired: () =>
          ref.read(sessionExpiryControllerProvider.notifier).markExpired(),
      clock: DateTime.now,
    ),
    ?logViewer,
    ErrorInterceptor(),
  ]);
  ref.onDispose(() {
    dio.close();
    refreshDio.close();
  });
  return dio;
}

@Riverpod(keepAlive: true)
ApiClient apiClient(Ref ref) => ApiClient(ref.watch(dioProvider));
