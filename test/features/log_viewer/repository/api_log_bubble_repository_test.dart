import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:tllab_mobile_app_flutter/features/log_viewer/repository/api_log_bubble_repository.dart';

void main() {
  late ApiLogBubbleRepository repository;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    repository = ApiLogBubbleRepository(SharedPreferencesAsync());
  });

  group('R13 - keep the bubble visibility across app launches', () {
    test('is hidden when nothing was stored', () async {
      expect(await repository.isVisible(), isFalse);
    });

    test('reads back the stored visibility', () async {
      await repository.setVisible(true);
      expect(await repository.isVisible(), isTrue);

      await repository.setVisible(false);
      expect(await repository.isVisible(), isFalse);
    });
  });
}
