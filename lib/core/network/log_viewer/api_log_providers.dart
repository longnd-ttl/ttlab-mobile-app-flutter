import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'api_log_entry.dart';
import 'api_log_interceptor.dart';

part 'api_log_providers.g.dart';

const maxApiLogEntries = 500;

// keepAlive: calls are recorded from app start, while no screen shows them.
/// The recorded API calls, newest first, at most [maxApiLogEntries].
@Riverpod(keepAlive: true)
class ApiLogController extends _$ApiLogController {
  @override
  List<ApiLogEntry> build() => const [];

  void add(ApiLogEntry entry) =>
      state = [entry, ...state.take(maxApiLogEntries - 1)];

  void clear() => state = const [];
}

// keepAlive: shared by the app Dio and the refresh-token Dio.
@Riverpod(keepAlive: true)
ApiLogInterceptor apiLogInterceptor(Ref ref) => ApiLogInterceptor(
  record: (entry) => ref.read(apiLogControllerProvider.notifier).add(entry),
  clock: DateTime.now,
);
