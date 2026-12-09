import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'api_log_bubble_repository.g.dart';

class ApiLogBubbleRepository {
  ApiLogBubbleRepository(this._preferences);

  static const _visibleKey = 'api_log_bubble_visible';

  final SharedPreferencesAsync _preferences;

  /// False when nothing was stored yet.
  Future<bool> isVisible() async =>
      await _preferences.getBool(_visibleKey) ?? false;

  Future<void> setVisible(bool visible) =>
      _preferences.setBool(_visibleKey, visible);
}

@Riverpod(keepAlive: true)
ApiLogBubbleRepository apiLogBubbleRepository(Ref ref) =>
    ApiLogBubbleRepository(SharedPreferencesAsync());
