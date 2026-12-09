import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/network/auth/token_refresher.dart';

import '../../../fixtures/fake_http_adapter.dart';
import '../../../fixtures/network_fixtures.dart';

void main() {
  late FakeHttpAdapter adapter;

  TokenRefresher refresherFor(FakeServer server) {
    adapter = FakeHttpAdapter(server);
    return TokenRefresher(
      fakeDio(adapter),
      path: '/auth/refresh-token',
      clock: () => fixedNow,
    );
  }

  test('posts the refresh token as the bearer token', () async {
    final refresher = refresherFor(
      (_) async => jsonResponse({
        'data': {
          'accessToken': {'token': 'access-2', 'expiresIn': 3600},
          'refreshToken': {'token': 'refresh-2'},
        },
      }),
    );

    await refresher.refresh('refresh-1');

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/auth/refresh-token');
    expect(request.headers['Authorization'], 'Bearer refresh-1');
  });

  test('returns the new tokens from the response data', () async {
    final refresher = refresherFor(
      (_) async => jsonResponse({
        'data': {
          'accessToken': {'token': 'access-2', 'expiresIn': 3600},
          'refreshToken': {'token': 'refresh-2'},
        },
      }),
    );

    final tokens = await refresher.refresh('refresh-1');

    expect(tokens, tokensFor('access-2', refreshToken: 'refresh-2'));
  });

  test('throws the DioException as is when the server rejects it', () async {
    final refresher = refresherFor(
      (_) async => jsonResponse(unauthorizedBody, status: 401),
    );

    final call = refresher.refresh('refresh-1');

    await expectLater(
      call,
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'statusCode',
          401,
        ),
      ),
    );
  });
}
