import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/network/client_headers.dart';

void main() {
  Map<String, String> headersFor({
    TargetPlatform platform = TargetPlatform.iOS,
    Duration offset = const Duration(hours: 9),
  }) => clientHeaders(
    platform: platform,
    appVersion: '2.3.0',
    timeZoneOffset: offset,
  );

  test('describes an iOS client in Japan', () {
    expect(headersFor(), {
      'x-client-device-type': 'mobile',
      'x-client-mobile-platform': 'ios',
      'x-current-version': '2.3.0',
      'x-timezone': '+09:00',
    });
  });

  test('reports android as the platform on Android', () {
    final headers = headersFor(platform: TargetPlatform.android);

    expect(headers['x-client-mobile-platform'], 'android');
  });

  const offsets = [
    (Duration(hours: -3, minutes: -30), '-03:30'),
    (Duration(hours: 5, minutes: 45), '+05:45'),
    (Duration.zero, '+00:00'),
  ];
  for (final (offset, expected) in offsets) {
    test('formats a time zone offset of $offset as $expected', () {
      expect(headersFor(offset: offset)['x-timezone'], expected);
    });
  }
}
