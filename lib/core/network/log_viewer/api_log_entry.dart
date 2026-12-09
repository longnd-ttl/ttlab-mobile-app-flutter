/// One API call as shown in the in-app API log.
class ApiLogEntry {
  const ApiLogEntry({
    required this.method,
    required this.uri,
    required this.startedAt,
    required this.duration,
    required this.statusCode,
    required this.requestHeaders,
    required this.requestBody,
    required this.responseBody,
    required this.errorMessage,
  });

  final String method;
  final Uri uri;
  final DateTime startedAt;
  final Duration duration;

  /// Null when no response came back, such as on a timeout or no connection.
  final int? statusCode;
  final Map<String, Object?> requestHeaders;
  final String? requestBody;
  final String? responseBody;
  final String? errorMessage;

  bool get isError => errorMessage != null || (statusCode ?? 0) >= 400;

  /// [startedAt] in device time as `HH:mm:ss.SSS`.
  String get startedAtLabel {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    final time = startedAt.toLocal();
    return '${twoDigits(time.hour)}:${twoDigits(time.minute)}:'
        '${twoDigits(time.second)}.'
        '${time.millisecond.toString().padLeft(3, '0')}';
  }
}
