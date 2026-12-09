import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/network/log_viewer/log_viewer_payload.dart';

import '../../../fixtures/network_fixtures.dart';

void main() {
  final loginRequest = RequestOptions(
    baseUrl: 'https://api.test',
    path: '/auth/login',
    method: 'POST',
    headers: {'Authorization': 'Bearer access-1', 'x-retry': 2},
    queryParameters: {'lang': 'ja', 'page': 1},
    data: {'email': 'user@example.com', 'password': 'secret'},
  );

  group('R4 - same JSON format as the existing Log Viewer', () {
    test(
      'builds the request log with method, uri, headers, data and query',
      () {
        expect(requestLog(7, loginRequest), {
          'id': 7,
          'request': {
            'method': 'POST',
            'uri': 'https://api.test/auth/login?lang=ja&page=1',
            'headers': {'Authorization': 'Bearer access-1', 'x-retry': 2},
            'data': {'email': 'user@example.com', 'password': 'secret'},
            'queryParameters': {'lang': 'ja', 'page': 1},
          },
        });
      },
    );

    test('builds the response log with status, message, uri and data', () {
      final response = Response<Object?>(
        requestOptions: loginRequest,
        statusCode: 200,
        statusMessage: 'OK',
        data: {
          'code': 200,
          'data': {'id': 'me'},
        },
      );

      expect(responseLog(7, response), {
        'id': 7,
        'response': {
          'status': 200,
          'message': 'OK',
          'uri': 'https://api.test/auth/login?lang=ja&page=1',
          'data': {
            'code': 200,
            'data': {'id': 'me'},
          },
        },
      });
    });

    test('builds the error log with status, type, server errors and body', () {
      final error = DioException.badResponse(
        statusCode: 400,
        requestOptions: loginRequest,
        response: Response<Object?>(
          requestOptions: loginRequest,
          statusCode: 400,
          data: notEnoughPointsBody,
        ),
      );

      final log = errorLog(7, error);

      expect(log['id'], 7);
      expect(log['error'], {
        'status': 400,
        'type': 'badResponse',
        'message': error.message,
        'uri': 'https://api.test/auth/login?lang=ja&page=1',
        'errors': notEnoughPointsBody['errors'],
        'data': notEnoughPointsBody,
      });
    });

    test('builds the error log of a connection failure without a body', () {
      final error = DioException.connectionError(
        requestOptions: loginRequest,
        reason: 'offline',
      );

      expect(errorLog(7, error)['error'], {
        'status': null,
        'type': 'connectionError',
        'message': error.message,
        'uri': 'https://api.test/auth/login?lang=ja&page=1',
        'errors': const <Object>[],
        'data': null,
      });
    });
  });

  group('R7 - multipart body', () {
    test('lists the fields and file names without the file content', () {
      final upload = RequestOptions(
        path: '/avatar',
        method: 'POST',
        data: FormData.fromMap({
          'name': 'avatar',
          'file': MultipartFile.fromBytes(
            List.filled(1024, 0),
            filename: 'a.png',
          ),
        }),
      );

      final request = requestLog(1, upload)['request']! as Map;

      expect(request['data'], {
        'fields': {'name': 'avatar'},
        'files': [
          {'field': 'file', 'filename': 'a.png', 'length': 1024},
        ],
      });
    });
  });

  group('R9 - send data unmasked', () {
    test('keeps the access token and the password as they were sent', () {
      final request = requestLog(1, loginRequest)['request']! as Map;

      expect((request['headers']! as Map)['Authorization'], 'Bearer access-1');
      expect((request['data']! as Map)['password'], 'secret');
    });
  });

  group('R10 - binary body', () {
    test('sends only the size of a binary request body', () {
      final upload = RequestOptions(
        path: '/upload',
        method: 'PUT',
        data: Uint8List(2048),
      );

      final request = requestLog(1, upload)['request']! as Map;

      expect(request['data'], {'bytes': 2048});
    });

    test('sends only the size of a binary response body', () {
      final download = RequestOptions(path: '/file.pdf');
      final response = Response<Object?>(
        requestOptions: download,
        statusCode: 200,
        data: Uint8List(4096),
      );

      final log = responseLog(1, response)['response']! as Map;

      expect(log['data'], {'bytes': 4096});
    });

    test('sends only the size of a binary error body', () {
      final download = RequestOptions(path: '/file.pdf');
      final error = DioException.badResponse(
        statusCode: 404,
        requestOptions: download,
        response: Response<Object?>(
          requestOptions: download,
          statusCode: 404,
          data: Uint8List(512),
        ),
      );

      final log = errorLog(1, error)['error']! as Map;

      expect(log['data'], {'bytes': 512});
      expect(log['errors'], isEmpty);
    });

    test('keeps a JSON list of numbers as it is', () {
      final request = RequestOptions(
        path: '/ids',
        method: 'POST',
        data: [1, 2, 3],
      );

      final log = requestLog(1, request)['request']! as Map;

      expect(log['data'], [1, 2, 3]);
    });
  });

  group('encodeLog', () {
    test('encodes a plain log as JSON', () {
      final log = {
        'id': 1,
        'request': {'method': 'GET'},
      };

      expect(jsonDecode(encodeLog(log)), log);
    });

    test('writes a value JSON cannot hold with its toString', () {
      final log = {'id': 1, 'data': DateTime.utc(2026, 1, 1)};

      expect(jsonDecode(encodeLog(log)), {
        'id': 1,
        'data': '2026-01-01 00:00:00.000Z',
      });
    });
  });
}
