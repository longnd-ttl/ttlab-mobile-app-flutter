import 'package:flutter/foundation.dart';

/// Headers the backend reads on every request to know which client sent it.
Map<String, String> clientHeaders({
  required TargetPlatform platform,
  required String appVersion,
}) => {
  'x-client-device-type': 'mobile',
  'x-client-mobile-platform': platform == TargetPlatform.iOS
      ? 'ios'
      : 'android',
  'x-current-version': appVersion,
};
