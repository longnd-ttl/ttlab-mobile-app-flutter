import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/network/api_client.dart';
import 'package:tllab_mobile_app_flutter/core/network/api_exception.dart';
import 'package:tllab_mobile_app_flutter/core/network/interceptors/auth_interceptor.dart';
import 'package:tllab_mobile_app_flutter/core/network/interceptors/error_interceptor.dart';
import 'package:tllab_mobile_app_flutter/core/network/log_viewer/api_log_entry.dart';
import 'package:tllab_mobile_app_flutter/core/network/log_viewer/api_log_interceptor.dart';

import '../../../fixtures/fake_http_adapter.dart';
import '../../../fixtures/network_fixtures.dart';

void main() {
  late List<ApiLogEntry> recorded;
  late DateTime now;

  setUp(() {
    recorded = [];
    now = fixedNow;
  });

  ApiLogInterceptor apiLog() =>
      ApiLogInterceptor(record: recorded.add, clock: () => now);

  Dio dioFor(FakeServer server) {
    final dio = fakeDio(FakeHttpAdapter(server));
    dio.interceptors.addAll([apiLog(), ErrorInterceptor()]);
    return dio;
  }

  group('R14 - record every API call', () {
    test('records a successful call with status, method, url, headers and both bodies', () async {
      final dio = dioFor((_) async => jsonResponse({'data': 'ok'}));

      await dio.post<Object?>(
        '/orders',
        data: {'item': 'pen'},
        queryParameters: {'page': 2},
        options: Options(headers: {'Authorization': 'Bearer access-1'}),
      );

      final entry = recorded.single;
      expect(entry.method, 'POST');
      expect(entry.uri, Uri.parse('https://api.test/orders?page=2'));
      expect(entry.statusCode, 200);
      expect(entry.requestHeaders['Authorization'], 'Bearer access-1');
      expect(entry.requestBody, contains('"item": "pen"'));
      expect(entry.responseBody, contains('"data": "ok"'));
      expect(entry.errorMessage, isNull);
      expect(entry.isError, isFalse);
    });

    test(
      'records a failed call with the status, response body and error message',
      () async {
        final client = ApiClient(
          dioFor((_) async => jsonResponse(notEnoughPointsBody, status: 400)),
        );

        await expectLater(client.get('/gifts'), throwsA(isA<ApiException>()));

        final entry = recorded.single;
        expect(entry.statusCode, 400);
        expect(entry.responseBody, contains('Not enough points'));
        expect(entry.errorMessage, startsWith('badResponse'));
        expect(entry.isError, isTrue);
      },
    );

    test('records a call that got no response with a null status', () async {
      final client = ApiClient(
        dioFor(
          (request) async => throw DioException.connectionError(
            requestOptions: request,
            reason: 'Connection refused',
          ),
        ),
      );

      await expectLater(client.get('/me'), throwsA(isA<ApiException>()));

      final entry = recorded.single;
      expect(entry.statusCode, isNull);
      expect(entry.responseBody, isNull);
      expect(entry.errorMessage, startsWith('connectionError'));
      expect(entry.isError, isTrue);
    });

    test(
      'records the 401, the token refresh call and the replayed request',
      () async {
        final refreshDio = fakeDio(
          FakeHttpAdapter((_) async => jsonResponse({'data': 'refreshed'})),
        )..interceptors.add(apiLog());
        final dio = fakeDio(
          FakeHttpAdapter(
            (request) async =>
                request.headers['Authorization'] == 'Bearer access-2'
                ? jsonResponse({'data': 'ok'})
                : jsonResponse(unauthorizedBody, status: 401),
          ),
        );
        dio.interceptors.addAll([
          apiLog(),
          AuthInterceptor(
            storage: InMemoryTokenStorage(tokensFor('access-1')),
            refreshTokens: (_) async {
              await refreshDio.post<Object?>('/auth/refresh');
              return tokensFor('access-2');
            },
            replay: dio.fetch,
            onSessionExpired: () {},
            clock: () => fixedNow,
          ),
          ErrorInterceptor(),
        ]);

        await ApiClient(dio).get('/me');

        expect(
          recorded.map((e) => '${e.method} ${e.uri.path} ${e.statusCode}'),
          ['GET /me 401', 'POST /auth/refresh 200', 'GET /me 200'],
        );
        expect(
          recorded.first.requestHeaders['Authorization'],
          'Bearer access-1',
        );
        expect(
          recorded.last.requestHeaders['Authorization'],
          'Bearer access-2',
        );
      },
    );
  });

  group('R15 - entry content', () {
    test('keeps the start time and the duration of the call', () async {
      final start = fixedNow;
      final dio = dioFor((_) async {
        now = start.add(const Duration(milliseconds: 350));
        return jsonResponse({'data': 'ok'});
      });

      await dio.get<Object?>('/me');

      expect(recorded.single.startedAt, start);
      expect(recorded.single.duration, const Duration(milliseconds: 350));
    });

    test('times a replayed request from when it was replayed', () async {
      final dio = fakeDio(
        FakeHttpAdapter((request) async {
          if (request.headers['Authorization'] == 'Bearer access-2') {
            return jsonResponse({'data': 'ok'});
          }
          now = fixedNow.add(const Duration(seconds: 1));
          return jsonResponse(unauthorizedBody, status: 401);
        }),
      );
      dio.interceptors.addAll([
        apiLog(),
        AuthInterceptor(
          storage: InMemoryTokenStorage(tokensFor('access-1')),
          refreshTokens: (_) async => tokensFor('access-2'),
          replay: dio.fetch,
          onSessionExpired: () {},
          clock: () => fixedNow,
        ),
        ErrorInterceptor(),
      ]);

      await ApiClient(dio).get('/me');

      expect(recorded.last.startedAt, fixedNow.add(const Duration(seconds: 1)));
      expect(recorded.last.duration, Duration.zero);
    });

    test('shows only the size of a binary body', () async {
      final dio = dioFor(
        (_) async => ResponseBody.fromBytes(Uint8List(4096), 200),
      );

      await dio.post<Object?>(
        '/files',
        data: Uint8List(2048),
        options: Options(responseType: ResponseType.bytes),
      );

      expect(recorded.single.requestBody, contains('"bytes": 2048'));
      expect(recorded.single.responseBody, contains('"bytes": 4096'));
    });

    test('shows the fields and file names of a multipart body', () async {
      final dio = dioFor((_) async => jsonResponse({'data': 'ok'}));

      await dio.post<Object?>(
        '/avatar',
        data: FormData.fromMap({
          'name': 'Long',
          'file': MultipartFile.fromBytes(Uint8List(10), filename: 'a.png'),
        }),
      );

      expect(recorded.single.requestBody, contains('"name": "Long"'));
      expect(recorded.single.requestBody, contains('"filename": "a.png"'));
    });
  });
}
