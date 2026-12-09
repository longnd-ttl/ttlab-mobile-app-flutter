// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_log_bubble_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the floating API log bubble is shown.

@ProviderFor(ApiLogBubbleController)
final apiLogBubbleControllerProvider = ApiLogBubbleControllerProvider._();

/// Whether the floating API log bubble is shown.
final class ApiLogBubbleControllerProvider
    extends $AsyncNotifierProvider<ApiLogBubbleController, bool> {
  /// Whether the floating API log bubble is shown.
  ApiLogBubbleControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'apiLogBubbleControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$apiLogBubbleControllerHash();

  @$internal
  @override
  ApiLogBubbleController create() => ApiLogBubbleController();
}

String _$apiLogBubbleControllerHash() =>
    r'b8ce0fae030e3cae5803c04604a267afa7822d6a';

/// Whether the floating API log bubble is shown.

abstract class _$ApiLogBubbleController extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
