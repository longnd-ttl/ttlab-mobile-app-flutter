import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/network/log_viewer/log_viewer_endpoint_store.dart';
import 'package:tllab_mobile_app_flutter/core/network/log_viewer/log_viewer_providers.dart';

class InMemoryLogViewerEndpointStore implements LogViewerEndpointStore {
  InMemoryLogViewerEndpointStore([this.saved]);

  String? saved;

  @override
  Future<String?> read() async => saved;

  @override
  Future<void> save(String endpoint) async => saved = endpoint;

  @override
  Future<void> clear() async => saved = null;
}

void main() {
  late InMemoryLogViewerEndpointStore store;

  ProviderContainer makeContainer() {
    final container = ProviderContainer(
      overrides: [logViewerEndpointStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('R3 - keep the endpoint across app launches', () {
    test('restores the saved endpoint', () async {
      store = InMemoryLogViewerEndpointStore('http://192.168.8.82:8080');
      final container = makeContainer();

      final endpoint = await container.read(
        logViewerEndpointControllerProvider.future,
      );

      expect(endpoint, Uri.parse('http://192.168.8.82:8080'));
    });

    test('starts with no endpoint when none was saved', () async {
      store = InMemoryLogViewerEndpointStore();
      final container = makeContainer();

      final endpoint = await container.read(
        logViewerEndpointControllerProvider.future,
      );

      expect(endpoint, isNull);
    });

    test('stores a new endpoint and exposes it', () async {
      store = InMemoryLogViewerEndpointStore();
      final container = makeContainer();
      await container.read(logViewerEndpointControllerProvider.future);

      await container
          .read(logViewerEndpointControllerProvider.notifier)
          .save(Uri.parse('http://192.168.8.82:8080'));

      expect(store.saved, 'http://192.168.8.82:8080');
      expect(
        container.read(logViewerEndpointControllerProvider).value,
        Uri.parse('http://192.168.8.82:8080'),
      );
    });
  });

  group('R1 - an empty endpoint turns sending logs off', () {
    test('forgets the saved endpoint when saving null', () async {
      store = InMemoryLogViewerEndpointStore('http://192.168.8.82:8080');
      final container = makeContainer();
      await container.read(logViewerEndpointControllerProvider.future);

      await container
          .read(logViewerEndpointControllerProvider.notifier)
          .save(null);

      expect(store.saved, isNull);
      expect(container.read(logViewerEndpointControllerProvider).value, isNull);
    });
  });
}
