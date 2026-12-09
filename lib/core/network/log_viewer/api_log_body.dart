import 'dart:convert';

import 'log_viewer_payload.dart';

const maxLogBodyLength = 100000;

const _json = JsonEncoder.withIndent('  ', _encodeAsText);

Object? _encodeAsText(Object? value) => value.toString();

/// Turns a request or response body into readable text: maps and lists as
/// indented JSON, files and bytes as in the Log Viewer payload, and anything
/// longer than [maxLogBodyLength] cut with a note of its full length.
String? formatLogBody(Object? data) {
  final text = switch (loggableBody(data)) {
    null => null,
    final String body => body,
    final body => _json.convert(body),
  };
  if (text == null || text.length <= maxLogBodyLength) return text;
  return '${text.substring(0, maxLogBodyLength)}\n'
      '... (truncated, ${text.length} chars)';
}
