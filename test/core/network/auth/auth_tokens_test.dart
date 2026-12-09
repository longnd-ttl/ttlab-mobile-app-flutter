import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/network/auth/auth_tokens.dart';

import '../../../fixtures/network_fixtures.dart';

void main() {
  group('fromServer', () {
    test('computes the expiry from expiresIn against the given time', () {
      final tokens = AuthTokens.fromServer({
        'accessToken': {
          'token': 'access-1',
          'expiresIn': 3600,
          'expiredAt': '2030-01-01T00:00:00Z',
        },
        'refreshToken': {'token': 'refresh-1', 'expiresIn': 86400},
      }, now: fixedNow);

      expect(
        tokens,
        AuthTokens(
          accessToken: 'access-1',
          accessTokenExpiresAt: fixedNow.add(const Duration(hours: 1)),
          refreshToken: 'refresh-1',
        ),
      );
    });

    test('falls back to expiredAt when expiresIn is zero', () {
      final tokens = AuthTokens.fromServer({
        'accessToken': {
          'token': 'access-1',
          'expiresIn': 0,
          'expiredAt': '2026-01-01T10:00:00Z',
        },
        'refreshToken': {'token': 'refresh-1'},
      }, now: fixedNow);

      expect(tokens.accessTokenExpiresAt, DateTime.utc(2026, 1, 1, 10));
    });

    test('keeps the current refresh token when the response has none', () {
      final tokens = AuthTokens.fromServer(
        {
          'accessToken': {'token': 'access-2', 'expiresIn': 3600},
          'refreshToken': <String, dynamic>{},
        },
        now: fixedNow,
        currentRefreshToken: 'refresh-1',
      );

      expect(tokens.refreshToken, 'refresh-1');
    });
  });

  group('expiresSoon', () {
    const cases = [
      (Duration(seconds: 31), false),
      (Duration(seconds: 30), true),
      (Duration.zero, true),
      (Duration(minutes: -5), true),
    ];
    for (final (validFor, expected) in cases) {
      test('is $expected when the token is valid for $validFor more', () {
        final tokens = tokensFor('access-1', validFor: validFor);

        expect(tokens.expiresSoon(fixedNow), expected);
      });
    }
  });

  test('survives a round trip through JSON', () {
    final tokens = tokensFor('access-1');

    expect(AuthTokens.fromJson(tokens.toJson()), tokens);
  });
}
