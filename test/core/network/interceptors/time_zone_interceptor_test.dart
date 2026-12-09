import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/network/interceptors/time_zone_interceptor.dart';

import '../../../fixtures/fake_http_adapter.dart';

void main() {
  late FakeHttpAdapter adapter;
  late Duration offset;

  setUp(() {
    adapter = FakeHttpAdapter((_) async => jsonResponse({'data': null}));
    offset = const Duration(hours: 9);
  });

  Future<List<Object?>> sentTimeZonesFor(int requests) async {
    final dio = fakeDio(adapter)
      ..interceptors.add(TimeZoneInterceptor(timeZoneOffset: () => offset));
    for (var i = 0; i < requests; i++) {
      await dio.get<Object?>('/me');
      offset = const Duration(hours: 7);
    }
    return adapter.requests.map((r) => r.headers['x-timezone']).toList();
  }

  test('sends the device time zone offset on a request', () async {
    expect(await sentTimeZonesFor(1), ['+09:00']);
  });

  test('reads the offset again for every request', () async {
    expect(await sentTimeZonesFor(2), ['+09:00', '+07:00']);
  });

  const offsets = [
    (Duration(hours: -3, minutes: -30), '-03:30'),
    (Duration(hours: 5, minutes: 45), '+05:45'),
    (Duration.zero, '+00:00'),
  ];
  for (final (offset, expected) in offsets) {
    test('formats a time zone offset of $offset as $expected', () {
      expect(formatTimeZoneOffset(offset), expected);
    });
  }
}
