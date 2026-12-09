import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/features/log_viewer/presentation/controller/api_log_bubble_controller.dart';
import 'package:tllab_mobile_app_flutter/features/log_viewer/repository/api_log_bubble_repository.dart';

class InMemoryApiLogBubbleRepository implements ApiLogBubbleRepository {
  InMemoryApiLogBubbleRepository({this.visible = false});

  bool visible;

  @override
  Future<bool> isVisible() async => visible;

  @override
  Future<void> setVisible(bool visible) async => this.visible = visible;
}

void main() {
  late InMemoryApiLogBubbleRepository repository;

  ProviderContainer makeContainer() {
    final container = ProviderContainer(
      overrides: [apiLogBubbleRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('R13 - bubble visibility', () {
    test('is hidden when nothing is stored', () async {
      repository = InMemoryApiLogBubbleRepository();
      final container = makeContainer();

      expect(
        await container.read(apiLogBubbleControllerProvider.future),
        isFalse,
      );
    });

    test('restores the stored visibility on start', () async {
      repository = InMemoryApiLogBubbleRepository(visible: true);
      final container = makeContainer();

      expect(
        await container.read(apiLogBubbleControllerProvider.future),
        isTrue,
      );
    });

    test('shows the bubble and stores it', () async {
      repository = InMemoryApiLogBubbleRepository();
      final container = makeContainer();
      await container.read(apiLogBubbleControllerProvider.future);

      await container.read(apiLogBubbleControllerProvider.notifier).show();

      expect(container.read(apiLogBubbleControllerProvider).value, isTrue);
      expect(repository.visible, isTrue);
    });

    test('hides the bubble and stores it', () async {
      repository = InMemoryApiLogBubbleRepository(visible: true);
      final container = makeContainer();
      await container.read(apiLogBubbleControllerProvider.future);

      await container.read(apiLogBubbleControllerProvider.notifier).hide();

      expect(container.read(apiLogBubbleControllerProvider).value, isFalse);
      expect(repository.visible, isFalse);
    });
  });
}
