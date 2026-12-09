// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_log_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The recorded API calls, newest first, at most [maxApiLogEntries].

@ProviderFor(ApiLogController)
final apiLogControllerProvider = ApiLogControllerProvider._();

/// The recorded API calls, newest first, at most [maxApiLogEntries].
final class ApiLogControllerProvider
    extends $NotifierProvider<ApiLogController, List<ApiLogEntry>> {
  /// The recorded API calls, newest first, at most [maxApiLogEntries].
  ApiLogControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'apiLogControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$apiLogControllerHash();

  @$internal
  @override
  ApiLogController create() => ApiLogController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<ApiLogEntry> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<ApiLogEntry>>(value),
    );
  }
}

String _$apiLogControllerHash() => r'ae4d8873458ce28a0e18f9d9f03cd63f1cfbfbf9';

/// The recorded API calls, newest first, at most [maxApiLogEntries].

abstract class _$ApiLogController extends $Notifier<List<ApiLogEntry>> {
  List<ApiLogEntry> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<ApiLogEntry>, List<ApiLogEntry>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<ApiLogEntry>, List<ApiLogEntry>>,
              List<ApiLogEntry>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(apiLogInterceptor)
final apiLogInterceptorProvider = ApiLogInterceptorProvider._();

final class ApiLogInterceptorProvider
    extends
        $FunctionalProvider<
          ApiLogInterceptor,
          ApiLogInterceptor,
          ApiLogInterceptor
        >
    with $Provider<ApiLogInterceptor> {
  ApiLogInterceptorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'apiLogInterceptorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$apiLogInterceptorHash();

  @$internal
  @override
  $ProviderElement<ApiLogInterceptor> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ApiLogInterceptor create(Ref ref) {
    return apiLogInterceptor(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ApiLogInterceptor value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ApiLogInterceptor>(value),
    );
  }
}

String _$apiLogInterceptorHash() => r'16383cfe788d16e3bf165b018ce55b4d1952c352';
