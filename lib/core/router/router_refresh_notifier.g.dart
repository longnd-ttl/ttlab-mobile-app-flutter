// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'router_refresh_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Refreshes the router only when the status it routes on changes, so the
/// same status set twice does not rebuild the navigation stack.
// Kept alive because the router it drives lives as long as the app.

@ProviderFor(routerRefresh)
final routerRefreshProvider = RouterRefreshProvider._();

/// Refreshes the router only when the status it routes on changes, so the
/// same status set twice does not rebuild the navigation stack.
// Kept alive because the router it drives lives as long as the app.

final class RouterRefreshProvider
    extends
        $FunctionalProvider<
          RouterRefreshNotifier,
          RouterRefreshNotifier,
          RouterRefreshNotifier
        >
    with $Provider<RouterRefreshNotifier> {
  /// Refreshes the router only when the status it routes on changes, so the
  /// same status set twice does not rebuild the navigation stack.
  // Kept alive because the router it drives lives as long as the app.
  RouterRefreshProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routerRefreshProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routerRefreshHash();

  @$internal
  @override
  $ProviderElement<RouterRefreshNotifier> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RouterRefreshNotifier create(Ref ref) {
    return routerRefresh(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RouterRefreshNotifier value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RouterRefreshNotifier>(value),
    );
  }
}

String _$routerRefreshHash() => r'ca8657bc7063a8489f12aff86342836e6cf47eb5';
