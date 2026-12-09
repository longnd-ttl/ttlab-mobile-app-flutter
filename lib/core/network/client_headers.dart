import 'package:flutter/foundation.dart';

/// Headers the backend reads on every request to know which client sent it.
Map<String, String> clientHeaders({
  required TargetPlatform platform,
  required String appVersion,
  required Duration timeZoneOffset,
}) => {
  'x-client-device-type': 'mobile',
  'x-client-mobile-platform': platform == TargetPlatform.iOS
      ? 'ios'
      : 'android',
  'x-current-version': appVersion,
  'x-timezone': _formatOffset(timeZoneOffset),
};

String _formatOffset(Duration offset) {
  final sign = offset.isNegative ? '-' : '+';
  final minutes = offset.inMinutes.abs();
  final hh = (minutes ~/ 60).toString().padLeft(2, '0');
  final mm = (minutes % 60).toString().padLeft(2, '0');
  return '$sign$hh:$mm';
}
