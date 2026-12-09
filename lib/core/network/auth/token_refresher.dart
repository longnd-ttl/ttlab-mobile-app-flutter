import 'package:dio/dio.dart';

import 'auth_tokens.dart';

/// Calls the refresh-token endpoint, sending the refresh token as the bearer
/// token.
///
/// [dio] must not carry `AuthInterceptor`: a refresh that ends in 401 would
/// otherwise try to refresh itself. Throws [DioException] as is, so the
/// interceptor can tell a rejected refresh token (401/403) from a network
/// failure.
class TokenRefresher {
  TokenRefresher(this._dio, {required this.path, required this.clock});

  final Dio _dio;
  final String path;
  final DateTime Function() clock;

  Future<AuthTokens> refresh(String refreshToken) async {
    final response = await _dio.post<Map<String, dynamic>>(
      path,
      options: Options(headers: {'Authorization': 'Bearer $refreshToken'}),
    );
    return AuthTokens.fromServer(
      response.data!['data'] as Map<String, dynamic>,
      now: clock(),
      currentRefreshToken: refreshToken,
    );
  }
}
