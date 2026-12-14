// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_status_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the user is signed in. Loading means the stored tokens are still
/// being read, so the router keeps the user on the splash screen.
///
/// Only tracks the status: the auth feature saves or clears the tokens itself,
/// then calls [markSignedIn] or [markSignedOut].
// Kept alive because the session outlives every screen.

@ProviderFor(AuthStatusController)
final authStatusControllerProvider = AuthStatusControllerProvider._();

/// Whether the user is signed in. Loading means the stored tokens are still
/// being read, so the router keeps the user on the splash screen.
///
/// Only tracks the status: the auth feature saves or clears the tokens itself,
/// then calls [markSignedIn] or [markSignedOut].
// Kept alive because the session outlives every screen.
final class AuthStatusControllerProvider
    extends $AsyncNotifierProvider<AuthStatusController, AuthStatus> {
  /// Whether the user is signed in. Loading means the stored tokens are still
  /// being read, so the router keeps the user on the splash screen.
  ///
  /// Only tracks the status: the auth feature saves or clears the tokens itself,
  /// then calls [markSignedIn] or [markSignedOut].
  // Kept alive because the session outlives every screen.
  AuthStatusControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authStatusControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authStatusControllerHash();

  @$internal
  @override
  AuthStatusController create() => AuthStatusController();
}

String _$authStatusControllerHash() =>
    r'1b291bb727574e665e684cda374ed44075265c9a';

/// Whether the user is signed in. Loading means the stored tokens are still
/// being read, so the router keeps the user on the splash screen.
///
/// Only tracks the status: the auth feature saves or clears the tokens itself,
/// then calls [markSignedIn] or [markSignedOut].
// Kept alive because the session outlives every screen.

abstract class _$AuthStatusController extends $AsyncNotifier<AuthStatus> {
  FutureOr<AuthStatus> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AuthStatus>, AuthStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AuthStatus>, AuthStatus>,
              AsyncValue<AuthStatus>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
