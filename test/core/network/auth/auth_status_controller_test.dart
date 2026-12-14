import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tllab_mobile_app_flutter/core/network/auth/auth_status.dart';
import 'package:tllab_mobile_app_flutter/core/network/auth/auth_status_controller.dart';
import 'package:tllab_mobile_app_flutter/core/network/auth/auth_tokens.dart';
import 'package:tllab_mobile_app_flutter/core/network/auth/session_expiry_controller.dart';
import 'package:tllab_mobile_app_flutter/core/network/auth/token_storage.dart';
import 'package:tllab_mobile_app_flutter/core/network/network_providers.dart';

import '../../../fixtures/network_fixtures.dart';

class MockTokenStorage extends Mock implements TokenStorage {}

void main() {
  ProviderContainer makeContainer(TokenStorage storage) =>
      ProviderContainer.test(
        retry: (_, _) => null,
        overrides: [tokenStorageProvider.overrideWithValue(storage)],
      );

  Future<ProviderContainer> signedInContainer() async {
    final container = makeContainer(InMemoryTokenStorage(tokensFor('a-1')));
    await container.read(authStatusControllerProvider.future);
    return container;
  }

  group('R1 - initial status from stored tokens', () {
    test('build returns authenticated when tokens are stored', () async {
      final container = makeContainer(InMemoryTokenStorage(tokensFor('a-1')));

      final status = await container.read(authStatusControllerProvider.future);

      expect(status, AuthStatus.authenticated);
    });

    test('build returns unauthenticated when no token is stored', () async {
      final container = makeContainer(InMemoryTokenStorage());

      final status = await container.read(authStatusControllerProvider.future);

      expect(status, AuthStatus.unauthenticated);
    });

    test(
      'build returns unauthenticated when the stored tokens cannot be read',
      () async {
        final storage = MockTokenStorage();
        when(storage.read).thenThrow(PlatformException(code: 'decrypt'));
        final container = makeContainer(storage);

        final status = await container.read(
          authStatusControllerProvider.future,
        );

        expect(status, AuthStatus.unauthenticated);
      },
    );
  });

  group('R2 - session expiry', () {
    test('switches to unauthenticated when the session expires', () async {
      final container = await signedInContainer();

      container.read(sessionExpiryControllerProvider.notifier).markExpired();

      expect(
        container.read(authStatusControllerProvider).value,
        AuthStatus.unauthenticated,
      );
    });

    test(
      'switches to unauthenticated when the session expires while the stored '
      'tokens are being read',
      () async {
        final read = Completer<AuthTokens?>();
        final storage = MockTokenStorage();
        when(storage.read).thenAnswer((_) => read.future);
        final container = makeContainer(storage);
        container.read(authStatusControllerProvider);

        container.read(sessionExpiryControllerProvider.notifier).markExpired();
        read.complete(tokensFor('a-1'));
        await pumpEventQueue();

        expect(
          container.read(authStatusControllerProvider).value,
          AuthStatus.unauthenticated,
        );
      },
    );

    test('stays authenticated while the session has not expired', () async {
      final container = await signedInContainer();

      container.read(sessionExpiryControllerProvider.notifier).reset();

      expect(
        container.read(authStatusControllerProvider).value,
        AuthStatus.authenticated,
      );
    });
  });

  group('R3 - sign in and sign out', () {
    test('markSignedIn switches to authenticated', () async {
      final container = makeContainer(InMemoryTokenStorage());
      await container.read(authStatusControllerProvider.future);

      container.read(authStatusControllerProvider.notifier).markSignedIn();

      expect(
        container.read(authStatusControllerProvider).value,
        AuthStatus.authenticated,
      );
    });

    test('markSignedIn resets the session expiry flag', () async {
      final container = makeContainer(InMemoryTokenStorage());
      await container.read(authStatusControllerProvider.future);
      container.read(sessionExpiryControllerProvider.notifier).markExpired();

      container.read(authStatusControllerProvider.notifier).markSignedIn();

      expect(container.read(sessionExpiryControllerProvider), isFalse);
    });

    test('markSignedOut switches to unauthenticated', () async {
      final container = await signedInContainer();

      container.read(authStatusControllerProvider.notifier).markSignedOut();

      expect(
        container.read(authStatusControllerProvider).value,
        AuthStatus.unauthenticated,
      );
    });
  });
}
