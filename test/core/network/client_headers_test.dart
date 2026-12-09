import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/network/client_headers.dart';

void main() {
  Map<String, String> headersFor({
    TargetPlatform platform = TargetPlatform.iOS,
  }) => clientHeaders(platform: platform, appVersion: '2.3.0');

  test('describes an iOS client', () {
    expect(headersFor(), {
      'x-client-device-type': 'mobile',
      'x-client-mobile-platform': 'ios',
      'x-current-version': '2.3.0',
    });
  });

  test('reports android as the platform on Android', () {
    final headers = headersFor(platform: TargetPlatform.android);

    expect(headers['x-client-mobile-platform'], 'android');
  });
}
