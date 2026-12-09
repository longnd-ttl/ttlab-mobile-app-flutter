import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/network/api_client.dart';
import 'package:tllab_mobile_app_flutter/core/network/api_exception.dart';
import 'package:tllab_mobile_app_flutter/core/network/interceptors/auth_interceptor.dart';
import 'package:tllab_mobile_app_flutter/core/network/interceptors/error_interceptor.dart';

import '../../fixtures/fake_http_adapter.dart';
import '../../fixtures/network_fixtures.dart';

void main() {
  late FakeHttpAdapter adapter;
  late ApiClient client;

  ApiClient clientFor(FakeServer server, {bool withErrorInterceptor = true}) {
    adapter = FakeHttpAdapter(server);
    final dio = fakeDio(adapter);
    if (withErrorInterceptor) dio.interceptors.add(ErrorInterceptor());
    return ApiClient(dio);
  }

  test('returns the data field of the server envelope', () async {
    client = clientFor(
      (_) async => jsonResponse({
        'code': 200,
        'message': 'OK',
        'data': {'id': 'o-1'},
      }),
    );

    final data = await client.get('/orders/o-1');

    expect(data, {'id': 'o-1'});
  });

  test('returns the whole body when the server sends no envelope', () async {
    client = clientFor((_) async => jsonResponse(['a', 'b']));

    final data = await client.get('/tags');

    expect(data, ['a', 'b']);
  });

  test('returns null when the envelope carries a null data field', () async {
    client = clientFor(
      (_) async => jsonResponse({'code': 200, 'message': 'OK', 'data': null}),
    );

    final data = await client.delete('/orders/o-1');

    expect(data, isNull);
  });

  test('throws ApiException carrying the server error key on a 4xx', () async {
    client = clientFor(
      (_) async => jsonResponse(notEnoughPointsBody, status: 400),
    );

    final call = client.post('/gifts', data: {'giftId': 'g-1'});

    await expectLater(
      call,
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 400)
            .having(
              (e) => e.hasErrorKey('point.error.point.notEnoughPoints'),
              'has the server error key',
              isTrue,
            ),
      ),
    );
  });

  test('throws a transient ApiException when the connection fails', () async {
    client = clientFor(
      (request) async => throw DioException.connectionError(
        requestOptions: request,
        reason: 'offline',
      ),
    );

    final call = client.get('/orders');

    await expectLater(
      call,
      throwsA(
        isA<ApiException>()
            .having((e) => e.type, 'type', ApiErrorType.noConnection)
            .having((e) => e.isTransient, 'isTransient', isTrue),
      ),
    );
  });

  test('throws ApiException even without the error interceptor', () async {
    client = clientFor(
      (_) async => jsonResponse(unauthorizedBody, status: 401),
      withErrorInterceptor: false,
    );

    final call = client.get('/me');

    await expectLater(
      call,
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
    );
  });

  test(
    'marks the request to skip the access token when auth is false',
    () async {
      client = clientFor((_) async => jsonResponse({'data': null}));

      await client.post('/auth/login', data: {'code': '123456'}, auth: false);

      expect(
        adapter.requests.single.extra[AuthInterceptor.skipAuthKey],
        isTrue,
      );
    },
  );

  test('does not mark the request when auth is left on', () async {
    client = clientFor((_) async => jsonResponse({'data': null}));

    await client.get('/me');

    expect(
      adapter.requests.single.extra,
      isNot(contains(AuthInterceptor.skipAuthKey)),
    );
  });
}
