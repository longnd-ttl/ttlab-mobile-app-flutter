import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

typedef FakeServer = Future<ResponseBody> Function(RequestOptions request);

/// Stands in for the network: every request is answered by [server] and
/// recorded in [requests].
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.server);

  final FakeServer server;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return server(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonResponse(Object? body, {int status = 200}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

Dio fakeDio(FakeHttpAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = adapter;
