import 'package:dio/dio.dart';

/// Sends the device time zone as `x-timezone`, read again for every request
/// because the offset changes with daylight saving time and travel while the
/// app stays open.
class TimeZoneInterceptor extends Interceptor {
  TimeZoneInterceptor({required this._timeZoneOffset});

  final Duration Function() _timeZoneOffset;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['x-timezone'] = formatTimeZoneOffset(_timeZoneOffset());
    handler.next(options);
  }
}

String formatTimeZoneOffset(Duration offset) {
  final sign = offset.isNegative ? '-' : '+';
  final minutes = offset.inMinutes.abs();
  final hh = (minutes ~/ 60).toString().padLeft(2, '0');
  final mm = (minutes % 60).toString().padLeft(2, '0');
  return '$sign$hh:$mm';
}
