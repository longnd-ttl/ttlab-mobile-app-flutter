import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/network/api_client.dart';
import 'package:tllab_mobile_app_flutter/core/network/api_exception.dart';
import 'package:tllab_mobile_app_flutter/core/network/interceptors/auth_interceptor.dart';
import 'package:tllab_mobile_app_flutter/core/network/interceptors/error_interceptor.dart';
import 'package:tllab_mobile_app_flutter/core/network/log_viewer/log_viewer_interceptor.dart';

import '../../../fixtures/fake_http_adapter.dart';
import '../../../fixtures/network_fixtures.dart';

void main() {
  final endpoint = Uri.parse('http://192.168.8.82:8080');
  late List<(Uri, Map<String, Object?>)> sent;
  late SendLog send;
  late Uri? currentEndpoint;
  late int lastId;

  setUp(() {
    sent = [];
    send = (endpoint, log) async => sent.add((endpoint, log));
    currentEndpoint = endpoint;
    lastId = 0;
  });

  LogViewerInterceptor logViewer() => LogViewerInterceptor(
    endpoint: () => currentEndpoint,
    send: (endpoint, log) => send(endpoint, log),
    nextId: () => ++lastId,
  );

  ApiClient clientFor(FakeServer server) {
    final dio = fakeDio(FakeHttpAdapter(server));
    dio.interceptors.addAll([logViewer(), ErrorInterceptor()]);
    return ApiClient(dio);
  }

  List<String> kinds() =>
      sent.map((entry) => entry.$2.keys.firstWhere((k) => k != 'id')).toList();

  List<Object?> ids() => sent.map((entry) => entry.$2['id']).toList();

  group('R4 - send every call to the Log Viewer', () {
    test('sends a request log and a response log with the same id', () async {
      final client = clientFor((_) async => jsonResponse({'data': 'ok'}));

      await client.get('/me');

      expect(kinds(), ['request', 'response']);
      expect(ids(), [1, 1]);
      expect(sent.map((entry) => entry.$1), everyElement(endpoint));
    });

    test('sends an error log for a failed request', () async {
      final client = clientFor(
        (_) async => jsonResponse(notEnoughPointsBody, status: 400),
      );

      await expectLater(client.get('/gifts'), throwsA(isA<ApiException>()));

      expect(kinds(), ['request', 'error']);
      expect(ids(), [1, 1]);
    });

    test('gives each request its own id', () async {
      final client = clientFor((_) async => jsonResponse({'data': 'ok'}));

      await client.get('/me');
      await client.get('/me');

      expect(ids(), [1, 1, 2, 2]);
    });

    test('sends nothing while no endpoint is set', () async {
      currentEndpoint = null;
      final client = clientFor((_) async => jsonResponse({'data': 'ok'}));

      await client.get('/me');

      expect(sent, isEmpty);
    });
  });

  group('R5 - never affects the real request', () {
    test('completes the request when sending the log fails', () async {
      send = (_, _) => Future.error(StateError('Log Viewer unreachable'));
      final client = clientFor((_) async => jsonResponse({'data': 'ok'}));

      expect(await client.get('/me'), 'ok');
    });

    test('completes the request when sending the log throws at once', () async {
      send = (_, _) => throw StateError('Log Viewer unreachable');
      final client = clientFor((_) async => jsonResponse({'data': 'ok'}));

      expect(await client.get('/me'), 'ok');
    });

    test('does not wait for the log to be sent', () async {
      send = (_, _) => Completer<void>().future;
      final client = clientFor((_) async => jsonResponse({'data': 'ok'}));

      expect(await client.get('/me'), 'ok');
    });
  });

  group('R6 - token refresh', () {
    test(
      'logs the replayed request under the id of the original request',
      () async {
        final storage = InMemoryTokenStorage(tokensFor('access-1'));
        final dio = fakeDio(
          FakeHttpAdapter(
            (request) async =>
                request.headers['Authorization'] == 'Bearer access-2'
                ? jsonResponse({'data': 'ok'})
                : jsonResponse(unauthorizedBody, status: 401),
          ),
        );
        dio.interceptors.addAll([
          AuthInterceptor(
            storage: storage,
            refreshTokens: (_) async => tokensFor('access-2'),
            replay: dio.fetch,
            onSessionExpired: () {},
            clock: () => fixedNow,
          ),
          logViewer(),
          ErrorInterceptor(),
        ]);

        await ApiClient(dio).get('/me');

        expect(kinds(), ['request', 'request', 'response']);
        expect(ids(), [1, 1, 1]);
        final sentTokens = sent
            .take(2)
            .map(
              (entry) =>
                  ((entry.$2['request']! as Map)['headers']!
                      as Map)['Authorization'],
            );
        expect(sentTokens, ['Bearer access-1', 'Bearer access-2']);
      },
    );
  });
}
