import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/network/auth/auth_status.dart';
import 'package:tllab_mobile_app_flutter/core/router/route_redirect.dart';

const unknown = AsyncLoading<AuthStatus>();
const signedIn = AsyncData(AuthStatus.authenticated);
const signedOut = AsyncData(AuthStatus.unauthenticated);

Matcher redirectsTo(String path, {String? from}) => isA<String>()
    .having((r) => Uri.parse(r).path, 'path', path)
    .having((r) => Uri.parse(r).queryParameters['from'], 'from', from);

void main() {
  group('R4 - splash while the status is unknown', () {
    test(
      'redirects a protected location to splash with the location in from',
      () {
        final result = resolveRedirect(unknown, Uri.parse('/orders/42'));

        expect(result, redirectsTo('/splash', from: '/orders/42'));
      },
    );

    test('does not redirect splash itself while the status is unknown', () {
      final result = resolveRedirect(unknown, Uri.parse('/splash?from=/'));

      expect(result, isNull);
    });
  });

  group('R5 - leaving splash', () {
    test('redirects splash to from when the status is known', () {
      final result = resolveRedirect(
        signedIn,
        Uri.parse('/splash?from=%2Forders%2F42'),
      );

      expect(result, '/orders/42');
    });

    test('redirects splash to home when authenticated and from is missing', () {
      final result = resolveRedirect(signedIn, Uri.parse('/splash'));

      expect(result, '/');
    });

    test(
      'redirects splash to login when unauthenticated and from is missing',
      () {
        final result = resolveRedirect(signedOut, Uri.parse('/splash'));

        expect(result, redirectsTo('/login'));
      },
    );
  });

  group('R6 - protected routes', () {
    test('redirects a protected location to login with the location in from '
        'when unauthenticated', () {
      final result = resolveRedirect(signedOut, Uri.parse('/orders/42'));

      expect(result, redirectsTo('/login', from: '/orders/42'));
    });

    test('keeps the query string of the original location in from', () {
      final result = resolveRedirect(
        signedOut,
        Uri.parse('/orders/42?tab=items'),
      );

      expect(result, redirectsTo('/login', from: '/orders/42?tab=items'));
    });

    test('does not redirect a protected location when authenticated', () {
      final result = resolveRedirect(signedIn, Uri.parse('/orders/42'));

      expect(result, isNull);
    });
  });

  group('R7 - public routes', () {
    test('does not redirect login when unauthenticated', () {
      final result = resolveRedirect(
        signedOut,
        Uri.parse('/login?from=%2Forders%2F42'),
      );

      expect(result, isNull);
    });

    test('redirects login to from when authenticated', () {
      final result = resolveRedirect(
        signedIn,
        Uri.parse('/login?from=%2Forders%2F42%3Ftab%3Ditems'),
      );

      expect(result, '/orders/42?tab=items');
    });

    test('redirects login to home when authenticated and from is missing', () {
      final result = resolveRedirect(signedIn, Uri.parse('/login'));

      expect(result, '/');
    });
  });

  group('R8 - from validation', () {
    for (final from in ['https://evil.example.com/x', '//evil.example.com/x']) {
      test('ignores a from that has a scheme or host: $from', () {
        final location = Uri(path: '/login', queryParameters: {'from': from});

        final result = resolveRedirect(signedIn, location);

        expect(result, '/');
      });
    }

    test('ignores a from that does not start with a slash', () {
      final result = resolveRedirect(
        signedIn,
        Uri.parse('/login?from=orders%2F42'),
      );

      expect(result, '/');
    });
  });

  group('R9 - failed status', () {
    test('treats a failed status as unauthenticated', () {
      final failed = AsyncError<AuthStatus>(StateError('x'), StackTrace.empty);

      final result = resolveRedirect(failed, Uri.parse('/orders/42'));

      expect(result, redirectsTo('/login', from: '/orders/42'));
    });
  });
}
