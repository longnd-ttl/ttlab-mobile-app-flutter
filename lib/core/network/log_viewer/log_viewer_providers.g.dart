// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'log_viewer_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(logViewerEndpointStore)
final logViewerEndpointStoreProvider = LogViewerEndpointStoreProvider._();

final class LogViewerEndpointStoreProvider
    extends
        $FunctionalProvider<
          LogViewerEndpointStore,
          LogViewerEndpointStore,
          LogViewerEndpointStore
        >
    with $Provider<LogViewerEndpointStore> {
  LogViewerEndpointStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'logViewerEndpointStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$logViewerEndpointStoreHash();

  @$internal
  @override
  $ProviderElement<LogViewerEndpointStore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LogViewerEndpointStore create(Ref ref) {
    return logViewerEndpointStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LogViewerEndpointStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LogViewerEndpointStore>(value),
    );
  }
}

String _$logViewerEndpointStoreHash() =>
    r'34001a118e2cd42c00094945a07e4461380b9a08';

/// The Log Viewer endpoint, or null while sending logs is off.
// keepAlive: the Dio interceptor reads it on every request, and it must not
// be reloaded from storage each time no widget watches it.

@ProviderFor(LogViewerEndpointController)
final logViewerEndpointControllerProvider =
    LogViewerEndpointControllerProvider._();

/// The Log Viewer endpoint, or null while sending logs is off.
// keepAlive: the Dio interceptor reads it on every request, and it must not
// be reloaded from storage each time no widget watches it.
final class LogViewerEndpointControllerProvider
    extends $AsyncNotifierProvider<LogViewerEndpointController, Uri?> {
  /// The Log Viewer endpoint, or null while sending logs is off.
  // keepAlive: the Dio interceptor reads it on every request, and it must not
  // be reloaded from storage each time no widget watches it.
  LogViewerEndpointControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'logViewerEndpointControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$logViewerEndpointControllerHash();

  @$internal
  @override
  LogViewerEndpointController create() => LogViewerEndpointController();
}

String _$logViewerEndpointControllerHash() =>
    r'0ec8673abced285a9b25487fd29c911c067b8105';

/// The Log Viewer endpoint, or null while sending logs is off.
// keepAlive: the Dio interceptor reads it on every request, and it must not
// be reloaded from storage each time no widget watches it.

abstract class _$LogViewerEndpointController extends $AsyncNotifier<Uri?> {
  FutureOr<Uri?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Uri?>, Uri?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Uri?>, Uri?>,
              AsyncValue<Uri?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(logViewerInterceptor)
final logViewerInterceptorProvider = LogViewerInterceptorProvider._();

final class LogViewerInterceptorProvider
    extends
        $FunctionalProvider<
          LogViewerInterceptor,
          LogViewerInterceptor,
          LogViewerInterceptor
        >
    with $Provider<LogViewerInterceptor> {
  LogViewerInterceptorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'logViewerInterceptorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$logViewerInterceptorHash();

  @$internal
  @override
  $ProviderElement<LogViewerInterceptor> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LogViewerInterceptor create(Ref ref) {
    return logViewerInterceptor(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LogViewerInterceptor value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LogViewerInterceptor>(value),
    );
  }
}

String _$logViewerInterceptorHash() =>
    r'35e7adc8cf0a094bd18c926f007d1fcf5d91a4f7';
