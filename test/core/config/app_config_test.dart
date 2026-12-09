import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/config/app_config.dart';

void main() {
  group('checkApiBaseUrl', () {
    for (final url in [
      'https://api.dev.example.com',
      'http://192.168.1.10:3000',
    ]) {
      test('accepts $url', () {
        expect(() => checkApiBaseUrl(url), returnsNormally);
      });
    }

    for (final url in ['', 'api.dev.example.com', 'ftp://api.example.com']) {
      test('rejects "$url" with a message naming the dart-define', () {
        expect(
          () => checkApiBaseUrl(url),
          throwsA(
            isA<StateError>().having(
              (e) => e.message,
              'message',
              contains('--dart-define=API_BASE_URL'),
            ),
          ),
        );
      });
    }
  });
}
