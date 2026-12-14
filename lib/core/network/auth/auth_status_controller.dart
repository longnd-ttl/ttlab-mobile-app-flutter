import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../utils/app_logger.dart';
import '../network_providers.dart';
import 'auth_status.dart';
import 'session_expiry_controller.dart';

part 'auth_status_controller.g.dart';

/// Whether the user is signed in. Loading means the stored tokens are still
/// being read, so the router keeps the user on the splash screen.
///
/// Only tracks the status: the auth feature saves or clears the tokens itself,
/// then calls [markSignedIn] or [markSignedOut].
// Kept alive because the session outlives every screen.
@Riverpod(keepAlive: true)
class AuthStatusController extends _$AuthStatusController {
  static const _tag = 'Auth';

  @override
  Future<AuthStatus> build() async {
    ref.listen(sessionExpiryControllerProvider, (_, expired) {
      if (expired) state = const AsyncData(AuthStatus.unauthenticated);
    });
    final storage = ref.watch(tokenStorageProvider);
    try {
      final tokens = await storage.read();
      // The session may expire while the read is pending; the tokens read
      // before that are already cleared, so they must not sign the user in.
      final expired = ref.read(sessionExpiryControllerProvider);
      return tokens == null || expired
          ? AuthStatus.unauthenticated
          : AuthStatus.authenticated;
    } catch (error, stackTrace) {
      // An entry the Keystore can no longer decrypt; AuthInterceptor clears it
      // on the next request, so the user only has to sign in again.
      AppLogger.e(
        _tag,
        'stored tokens are unreadable, treating the user as signed out',
        error,
        stackTrace,
      );
      return AuthStatus.unauthenticated;
    }
  }

  void markSignedIn() {
    ref.read(sessionExpiryControllerProvider.notifier).reset();
    state = const AsyncData(AuthStatus.authenticated);
  }

  void markSignedOut() => state = const AsyncData(AuthStatus.unauthenticated);
}
