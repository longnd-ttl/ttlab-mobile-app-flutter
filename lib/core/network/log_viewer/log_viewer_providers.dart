import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'log_viewer_endpoint.dart';
import 'log_viewer_endpoint_store.dart';
import 'log_viewer_interceptor.dart';
import 'log_viewer_payload.dart';

part 'log_viewer_providers.g.dart';

// keepAlive: LogViewerEndpointController below is kept alive and watches this
// store, so it lives for the whole app session anyway.
@Riverpod(keepAlive: true)
LogViewerEndpointStore logViewerEndpointStore(Ref ref) =>
    SharedPreferencesLogViewerEndpointStore(SharedPreferencesAsync());

// keepAlive: the Dio interceptor reads it on every request, and it must not
// be reloaded from storage each time no widget watches it.
/// The Log Viewer endpoint, or null while sending logs is off.
@Riverpod(keepAlive: true)
class LogViewerEndpointController extends _$LogViewerEndpointController {
  @override
  Future<Uri?> build() async {
    final saved = await ref.watch(logViewerEndpointStoreProvider).read();
    return saved == null ? null : parseLogViewerEndpoint(saved);
  }

  /// Stores [endpoint], or turns sending logs off when it is null.
  Future<void> save(Uri? endpoint) async {
    final store = ref.read(logViewerEndpointStoreProvider);
    state = await AsyncValue.guard(() async {
      if (endpoint == null) {
        await store.clear();
      } else {
        await store.save(endpoint.toString());
      }
      return endpoint;
    });
  }
}

// keepAlive: shared by the app Dio and the refresh-token Dio, and the id
// counter must not restart while the app runs.
@Riverpod(keepAlive: true)
LogViewerInterceptor logViewerInterceptor(Ref ref) {
  // Starts loading the saved endpoint before the first request goes out.
  ref.read(logViewerEndpointControllerProvider);
  final sender = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 3),
      sendTimeout: const Duration(seconds: 3),
      receiveTimeout: const Duration(seconds: 3),
      contentType: Headers.textPlainContentType,
      responseType: ResponseType.plain,
    ),
  );
  ref.onDispose(sender.close);
  var lastId = 0;
  return LogViewerInterceptor(
    endpoint: () => ref.read(logViewerEndpointControllerProvider).value,
    send: (endpoint, log) =>
        sender.postUri<void>(endpoint, data: encodeLog(log)),
    nextId: () => ++lastId,
  );
}
