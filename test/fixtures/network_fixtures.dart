import 'package:tllab_mobile_app_flutter/core/network/auth/auth_tokens.dart';
import 'package:tllab_mobile_app_flutter/core/network/auth/token_storage.dart';

final fixedNow = DateTime.utc(2026, 1, 1, 9);

AuthTokens tokensFor(
  String accessToken, {
  Duration validFor = const Duration(hours: 1),
  String refreshToken = 'refresh-1',
}) => AuthTokens(
  accessToken: accessToken,
  accessTokenExpiresAt: fixedNow.add(validFor),
  refreshToken: refreshToken,
);

const unauthorizedBody = {
  'code': 401,
  'message': 'Unauthorized',
  'errors': <Object>[],
};

const notEnoughPointsBody = {
  'code': 400,
  'message': 'Bad Request',
  'errors': [
    {
      'key': 'point',
      'errorCode': 1001,
      'message': 'Not enough points',
      'errorKey': 'point.error.point.notEnoughPoints',
    },
  ],
};

class InMemoryTokenStorage implements TokenStorage {
  InMemoryTokenStorage([this.tokens]);

  AuthTokens? tokens;

  @override
  Future<AuthTokens?> read() async => tokens;

  @override
  Future<void> save(AuthTokens tokens) async => this.tokens = tokens;

  @override
  Future<void> clear() async => tokens = null;
}
