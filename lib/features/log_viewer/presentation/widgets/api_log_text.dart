import '../../../../core/network/log_viewer/api_log_body.dart';
import '../../../../core/network/log_viewer/api_log_entry.dart';

String apiLogOverviewText(ApiLogEntry entry) => [
  'Method: ${entry.method}',
  'URL: ${entry.uri}',
  'Status: ${entry.statusCode ?? 'no response'}',
  'Started at: ${entry.startedAtLabel}',
  'Duration: ${entry.duration.inMilliseconds} ms',
  if (entry.errorMessage case final error?) 'Error: $error',
].join('\n');

String apiLogRequestText(ApiLogEntry entry) => [
  'Headers:',
  formatLogBody(entry.requestHeaders) ?? '{}',
  '',
  'Body:',
  entry.requestBody ?? '(empty)',
].join('\n');

String apiLogResponseText(ApiLogEntry entry) => entry.responseBody ?? '(empty)';

String apiLogFullText(ApiLogEntry entry) => [
  apiLogOverviewText(entry),
  '',
  '--- Request ---',
  apiLogRequestText(entry),
  '',
  '--- Response ---',
  apiLogResponseText(entry),
].join('\n');
