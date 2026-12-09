import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../repository/api_log_bubble_repository.dart';

part 'api_log_bubble_controller.g.dart';

// keepAlive: the bubble sits above every screen for the whole app session.
/// Whether the floating API log bubble is shown.
@Riverpod(keepAlive: true)
class ApiLogBubbleController extends _$ApiLogBubbleController {
  @override
  Future<bool> build() => ref.watch(apiLogBubbleRepositoryProvider).isVisible();

  Future<void> show() => _setVisible(true);

  Future<void> hide() => _setVisible(false);

  Future<void> _setVisible(bool visible) async {
    final repository = ref.read(apiLogBubbleRepositoryProvider);
    state = await AsyncValue.guard(() async {
      await repository.setVisible(visible);
      return visible;
    });
  }
}
