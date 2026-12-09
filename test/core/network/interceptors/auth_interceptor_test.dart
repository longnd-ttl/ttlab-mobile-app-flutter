import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/network/api_client.dart';
import 'package:tllab_mobile_app_flutter/core/network/api_exception.dart';
import 'package:tllab_mobile_app_flutter/core/network/auth/auth_tokens.dart';
import 'package:tllab_mobile_app_flutter/core/network/interceptors/auth_interceptor.dart';
import 'package:tllab_mobile_app_flutter/core/network/interceptors/error_interceptor.dart';

import '../../../fixtures/fake_http_adapter.dart';
import '../../../fixtures/network_fixtures.dart';

/// Accepts only the access token in [validToken]; any other token gets a 401.
class FakeAuthServer {
  String validToken = 'access-2';

  Future<ResponseBody> call(RequestOptions request) async =>
      request.headers['Authorization'] == 'Bearer $validToken'
      ? jsonResponse({
          'data': {'id': 'me'},
        })
      : jsonResponse(unauthorizedBody, status: 401);
}

/// Throws on [read] the way a Keystore entry that can no longer be decrypted
/// does, until [clear] deletes it.
class UnreadableTokenStorage extends InMemoryTokenStorage {
  UnreadableTokenStorage() : super(tokensFor('access-1'));

  bool unreadable = true;

  @override
  Future<AuthTokens?> read() async {
    if (unreadable) throw const FormatException('cannot decrypt');
    return super.read();
  }

  @override
  Future<void> clear() async {
    unreadable = false;
    await super.clear();
  }
}

void main() {
  late InMemoryTokenStorage storage;
  late FakeAuthServer server;
  late FakeHttpAdapter adapter;
  late ApiClient client;
  late int refreshCalls;
  late int sessionExpiredCalls;
  late AuthTokens? tokensWhenSessionExpired;
  late Future<AuthTokens> Function(String refreshToken) refreshBehaviour;

  setUp(() {
    storage = InMemoryTokenStorage(tokensFor('access-1'));
    server = FakeAuthServer();
    adapter = FakeHttpAdapter((request) => server(request));
    refreshCalls = 0;
    sessionExpiredCalls = 0;
    tokensWhenSessionExpired = null;
    refreshBehaviour = (_) async => tokensFor('access-2');

    final dio = fakeDio(adapter);
    dio.interceptors.addAll([
      AuthInterceptor(
        storage: storage,
        refreshTokens: (refreshToken) {
          refreshCalls++;
          return refreshBehaviour(refreshToken);
        },
        replay: dio.fetch,
        onSessionExpired: () {
          sessionExpiredCalls++;
          tokensWhenSessionExpired = storage.tokens;
        },
        clock: () => fixedNow,
      ),
      ErrorInterceptor(),
    ]);
    client = ApiClient(dio);
  });

  ApiClient clientWith(InMemoryTokenStorage tokenStorage) {
    final dio = fakeDio(adapter);
    dio.interceptors.addAll([
      AuthInterceptor(
        storage: tokenStorage,
        refreshTokens: refreshBehaviour,
        replay: dio.fetch,
        onSessionExpired: () => sessionExpiredCalls++,
        clock: () => fixedNow,
      ),
      ErrorInterceptor(),
    ]);
    return ApiClient(dio);
  }

  DioException refreshRejectedWith(int status) {
    final request = RequestOptions(path: '/auth/refresh-token');
    return DioException(
      requestOptions: request,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: request, statusCode: status),
    );
  }

  List<Object?> sentTokens() =>
      adapter.requests.map((r) => r.headers['Authorization']).toList();

  group('onRequest', () {
    test('attaches the stored access token as a bearer token', () async {
      server.validToken = 'access-1';

      await client.get('/me');

      expect(sentTokens(), ['Bearer access-1']);
    });

    test('sends no token when none is stored', () async {
      storage.tokens = null;

      await expectLater(client.get('/me'), throwsA(isA<ApiException>()));

      expect(sentTokens(), [null]);
    });

    test('sends no token when the call opts out of auth', () async {
      await expectLater(
        client.post('/auth/login', auth: false),
        throwsA(isA<ApiException>()),
      );

      expect(sentTokens(), [null]);
    });

    test('refreshes first when the token expires within 30 s', () async {
      storage.tokens = tokensFor(
        'access-1',
        validFor: const Duration(seconds: 10),
      );

      await client.get('/me');

      expect(refreshCalls, 1);
      expect(sentTokens(), ['Bearer access-2']);
    });

    test('sends the old token when the early refresh fails', () async {
      storage.tokens = tokensFor(
        'access-1',
        validFor: const Duration(seconds: 10),
      );
      server.validToken = 'access-1';
      refreshBehaviour = (_) async => throw DioException.connectionError(
        requestOptions: RequestOptions(path: '/auth/refresh-token'),
        reason: 'offline',
      );

      await client.get('/me');

      expect(sentTokens(), ['Bearer access-1']);
    });

    test(
      'sends the old token when the early refresh response is unreadable',
      () async {
        storage.tokens = tokensFor(
          'access-1',
          validFor: const Duration(seconds: 10),
        );
        server.validToken = 'access-1';
        refreshBehaviour = (_) async =>
            AuthTokens.fromServer(const {}, now: fixedNow);

        await client.get('/me');

        expect(sentTokens(), ['Bearer access-1']);
        expect(sessionExpiredCalls, 0);
      },
    );

    test('ends the session and sends no token when the stored tokens are '
        'unreadable', () async {
      final unreadable = UnreadableTokenStorage();

      await expectLater(
        clientWith(unreadable).get('/me'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
      );

      expect(sentTokens(), [null]);
      expect(sessionExpiredCalls, 1);
      expect(await unreadable.read(), isNull);
    });
  });

  group('onError on a 401', () {
    test('refreshes and replays the request with the new token', () async {
      final data = await client.get('/me');

      expect(data, {'id': 'me'});
      expect(sentTokens(), ['Bearer access-1', 'Bearer access-2']);
      expect(storage.tokens, tokensFor('access-2'));
    });

    test('refreshes only once for concurrent 401s', () async {
      await Future.wait([client.get('/me'), client.get('/me')]);

      expect(refreshCalls, 1);
    });

    test(
      'replays without refreshing when the token was already refreshed',
      () async {
        adapter = FakeHttpAdapter((request) async {
          storage.tokens = tokensFor('access-2');
          return server(request);
        });
        final dio = fakeDio(adapter);
        dio.interceptors.add(
          AuthInterceptor(
            storage: storage,
            refreshTokens: (_) async {
              refreshCalls++;
              return tokensFor('access-3');
            },
            replay: dio.fetch,
            onSessionExpired: () => sessionExpiredCalls++,
            clock: () => fixedNow,
          ),
        );

        await ApiClient(dio).get('/me');

        expect(refreshCalls, 0);
        expect(sentTokens(), ['Bearer access-1', 'Bearer access-2']);
      },
    );

    for (final status in [401, 403]) {
      test(
        'ends the session when the refresh token is rejected with $status',
        () async {
          refreshBehaviour = (_) async => throw refreshRejectedWith(status);

          await expectLater(
            client.get('/me'),
            throwsA(
              isA<ApiException>().having((e) => e.statusCode, 'status', 401),
            ),
          );

          expect(sessionExpiredCalls, 1);
          expect(storage.tokens, isNull);
        },
      );
    }

    test('clears the tokens before reporting the session as expired', () async {
      refreshBehaviour = (_) async => throw refreshRejectedWith(401);
      tokensWhenSessionExpired = tokensFor('not-reported');

      await expectLater(client.get('/me'), throwsA(isA<ApiException>()));

      expect(sessionExpiredCalls, 1);
      expect(tokensWhenSessionExpired, isNull);
    });

    test(
      'keeps the session when the refresh fails for lack of network',
      () async {
        refreshBehaviour = (_) async => throw DioException.connectionError(
          requestOptions: RequestOptions(path: '/auth/refresh-token'),
          reason: 'offline',
        );

        await expectLater(client.get('/me'), throwsA(isA<ApiException>()));

        expect(sessionExpiredCalls, 0);
        expect(storage.tokens, tokensFor('access-1'));
      },
    );

    test(
      'ends the session when the replayed request still gets a 401',
      () async {
        server.validToken = 'none';

        await expectLater(
          client.get('/me'),
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'status', 401),
          ),
        );

        expect(adapter.requests, hasLength(2));
        expect(sessionExpiredCalls, 1);
        expect(storage.tokens, isNull);
      },
    );

    test('passes the 401 on when the refresh response is unreadable', () async {
      refreshBehaviour = (_) async =>
          AuthTokens.fromServer(const {}, now: fixedNow);

      await expectLater(
        client.get('/me'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
      );

      expect(sessionExpiredCalls, 0);
    });

    test('does not replay a multipart upload', () async {
      await expectLater(
        client.post('/avatar', data: FormData.fromMap({'name': 'a.png'})),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
      );

      expect(refreshCalls, 1);
      expect(adapter.requests, hasLength(1));
    });

    test(
      'does not refresh after a 401 on a request sent without a token',
      () async {
        await expectLater(
          client.post('/auth/login', auth: false),
          throwsA(isA<ApiException>()),
        );

        expect(refreshCalls, 0);
      },
    );
  });
}
