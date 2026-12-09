import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/network/log_viewer/log_viewer_endpoint.dart';

void main() {
  group('R1 - accept IP:port or a full URL', () {
    test('turns IP:port into an http URL', () {
      expect(
        parseLogViewerEndpoint('192.168.8.82:8080'),
        Uri.parse('http://192.168.8.82:8080'),
      );
    });

    test('keeps a full http URL as given', () {
      expect(
        parseLogViewerEndpoint('http://192.168.8.82:8080/logs'),
        Uri.parse('http://192.168.8.82:8080/logs'),
      );
    });

    test('accepts an https URL', () {
      expect(
        parseLogViewerEndpoint('https://logs.example.com'),
        Uri.parse('https://logs.example.com'),
      );
    });

    test('ignores spaces around the input', () {
      expect(
        parseLogViewerEndpoint('  192.168.8.82:8080 '),
        Uri.parse('http://192.168.8.82:8080'),
      );
    });
  });

  group('R2 - reject a malformed endpoint', () {
    const malformed = {
      'an empty input': '',
      'a port that is not a number': '192.168.8.82:abc',
      'a port above 65535': '192.168.8.82:70000',
      'a scheme other than http or https': 'ftp://192.168.8.82:21',
      'a missing host': 'http://:8080',
      'spaces inside the address': '192.168 .8.82:8080',
    };
    for (final MapEntry(key: name, value: input) in malformed.entries) {
      test('returns null for $name', () {
        expect(parseLogViewerEndpoint(input), isNull);
      });
    }
  });
}
