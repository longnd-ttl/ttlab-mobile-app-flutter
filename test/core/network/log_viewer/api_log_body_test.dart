import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/network/log_viewer/api_log_body.dart';

void main() {
  group('R15 - body text', () {
    test('indents a JSON body', () {
      expect(formatLogBody({'a': 1}), '{\n  "a": 1\n}');
    });

    test('keeps a text body as it is', () {
      expect(formatLogBody('plain text'), 'plain text');
    });

    test('is null when there is no body', () {
      expect(formatLogBody(null), isNull);
    });

    test('writes a value JSON cannot hold with its toString', () {
      expect(
        formatLogBody({'at': Uri.parse('https://a.test')}),
        contains('"at": "https://a.test"'),
      );
    });
  });

  group('A5 - very large body', () {
    test('keeps a body of exactly the limit whole', () {
      final body = 'x' * maxLogBodyLength;

      expect(formatLogBody(body), body);
    });

    test('cuts a longer body and notes its full length', () {
      final body = 'x' * (maxLogBodyLength + 5);

      final text = formatLogBody(body)!;

      expect(text, startsWith('x' * maxLogBodyLength));
      expect(text.substring(maxLogBodyLength), contains('truncated'));
      expect(text, endsWith('${maxLogBodyLength + 5} chars)'));
    });
  });
}
