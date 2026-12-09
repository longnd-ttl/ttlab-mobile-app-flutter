import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/config/app_environment.dart';

void main() {
  group('R8 - Log Viewer exists only on dev and stg', () {
    test('reads each known environment name', () {
      expect(AppEnvironment.fromName('dev'), AppEnvironment.dev);
      expect(AppEnvironment.fromName('stg'), AppEnvironment.stg);
      expect(AppEnvironment.fromName('prod'), AppEnvironment.prod);
    });

    test('falls back to prod when the name is missing or unknown', () {
      expect(AppEnvironment.fromName(''), AppEnvironment.prod);
      expect(AppEnvironment.fromName('staging'), AppEnvironment.prod);
    });

    test('enables the Log Viewer on dev and stg only', () {
      expect(AppEnvironment.dev.hasLogViewer, isTrue);
      expect(AppEnvironment.stg.hasLogViewer, isTrue);
      expect(AppEnvironment.prod.hasLogViewer, isFalse);
    });
  });
}
