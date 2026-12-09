// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_log_bubble_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(apiLogBubbleRepository)
final apiLogBubbleRepositoryProvider = ApiLogBubbleRepositoryProvider._();

final class ApiLogBubbleRepositoryProvider
    extends
        $FunctionalProvider<
          ApiLogBubbleRepository,
          ApiLogBubbleRepository,
          ApiLogBubbleRepository
        >
    with $Provider<ApiLogBubbleRepository> {
  ApiLogBubbleRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'apiLogBubbleRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$apiLogBubbleRepositoryHash();

  @$internal
  @override
  $ProviderElement<ApiLogBubbleRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ApiLogBubbleRepository create(Ref ref) {
    return apiLogBubbleRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ApiLogBubbleRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ApiLogBubbleRepository>(value),
    );
  }
}

String _$apiLogBubbleRepositoryHash() =>
    r'd6407634f05b016d857fd39d4f494f15121478d6';
