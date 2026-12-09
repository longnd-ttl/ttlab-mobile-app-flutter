import 'dart:convert';

import 'package:dio/dio.dart';

// The payloads keep the format of the existing Log Viewer desktop app:
// `{id, request}`, `{id, response}` and `{id, error}`, paired by `id`.

// Headers and query are copied because the log is sent later, and a replayed
// request may change them in the meantime.
Map<String, Object?> requestLog(Object id, RequestOptions options) => {
  'id': id,
  'request': {
    'method': options.method,
    'uri': options.uri.toString(),
    'headers': Map.of(options.headers),
    'data': _body(options.data),
    'queryParameters': Map.of(options.queryParameters),
  },
};

Map<String, Object?> responseLog(Object id, Response<Object?> response) => {
  'id': id,
  'response': {
    'status': response.statusCode,
    'message': response.statusMessage,
    'uri': response.requestOptions.uri.toString(),
    'data': response.data,
  },
};

Map<String, Object?> errorLog(Object id, DioException error) {
  final body = error.response?.data;
  return {
    'id': id,
    'error': {
      'status': error.response?.statusCode,
      'type': error.type.name,
      'message': error.message,
      'uri': error.requestOptions.uri.toString(),
      'errors': body is Map && body['errors'] is List
          ? body['errors']
          : const <Object>[],
      'data': body,
    },
  };
}

/// Encodes [log] as JSON, writing any value JSON cannot hold with its
/// `toString()`, so one odd body never stops a log from being sent.
String encodeLog(Map<String, Object?> log) =>
    jsonEncode(log, toEncodable: (value) => value.toString());

Object? _body(Object? data) => data is FormData
    ? {
        'fields': {for (final field in data.fields) field.key: field.value},
        'files': [
          for (final file in data.files)
            {
              'field': file.key,
              'filename': file.value.filename,
              'length': file.value.length,
            },
        ],
      }
    : data;
