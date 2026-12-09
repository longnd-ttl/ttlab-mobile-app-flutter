import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'session_expiry_controller.g.dart';

/// Becomes `true` when the server rejects the refresh token, so the session
/// cannot be recovered. The router listens to it to send the user to login,
/// and the login flow calls [reset] once the user is signed in again.
// Kept alive because the session outlives every screen.
@Riverpod(keepAlive: true)
class SessionExpiryController extends _$SessionExpiryController {
  @override
  bool build() => false;

  void markExpired() => state = true;

  void reset() => state = false;
}
