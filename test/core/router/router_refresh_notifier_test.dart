import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/network/auth/auth_status_controller.dart';
import 'package:tllab_mobile_app_flutter/core/network/network_providers.dart';
import 'package:tllab_mobile_app_flutter/core/router/router_refresh_notifier.dart';

import '../../fixtures/network_fixtures.dart';

void main() {
  late ProviderContainer container;
  late int notifications;

  setUp(() async {
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        tokenStorageProvider.overrideWithValue(
          InMemoryTokenStorage(tokensFor('a-1')),
        ),
      ],
    );
    final notifier = container.read(routerRefreshProvider);
    await container.read(authStatusControllerProvider.future);
    notifications = 0;
    notifier.addListener(() => notifications++);
  });

  group('R10 - rerun the guard on status change', () {
    test('notifies listeners when the auth status changes', () {
      container.read(authStatusControllerProvider.notifier).markSignedOut();

      expect(notifications, 1);
    });

    test('does not notify listeners when the auth status stays the same', () {
      container.read(authStatusControllerProvider.notifier).markSignedIn();

      expect(notifications, 0);
    });
  });
}
