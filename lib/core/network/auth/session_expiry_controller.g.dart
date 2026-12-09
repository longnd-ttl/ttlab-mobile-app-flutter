// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_expiry_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Becomes `true` when the server rejects the refresh token, so the session
/// cannot be recovered. The router listens to it to send the user to login,
/// and the login flow calls [reset] once the user is signed in again.
// Kept alive because the session outlives every screen.

@ProviderFor(SessionExpiryController)
final sessionExpiryControllerProvider = SessionExpiryControllerProvider._();

/// Becomes `true` when the server rejects the refresh token, so the session
/// cannot be recovered. The router listens to it to send the user to login,
/// and the login flow calls [reset] once the user is signed in again.
// Kept alive because the session outlives every screen.
final class SessionExpiryControllerProvider
    extends $NotifierProvider<SessionExpiryController, bool> {
  /// Becomes `true` when the server rejects the refresh token, so the session
  /// cannot be recovered. The router listens to it to send the user to login,
  /// and the login flow calls [reset] once the user is signed in again.
  // Kept alive because the session outlives every screen.
  SessionExpiryControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionExpiryControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionExpiryControllerHash();

  @$internal
  @override
  SessionExpiryController create() => SessionExpiryController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$sessionExpiryControllerHash() =>
    r'7f43efe1a8a8babfafbb927a5e0827cfeabb45a5';

/// Becomes `true` when the server rejects the refresh token, so the session
/// cannot be recovered. The router listens to it to send the user to login,
/// and the login flow calls [reset] once the user is signed in again.
// Kept alive because the session outlives every screen.

abstract class _$SessionExpiryController extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
