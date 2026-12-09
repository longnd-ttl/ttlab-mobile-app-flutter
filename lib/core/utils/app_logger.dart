import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

abstract final class AppLogger {
  /// Tags whose debug logs are printed. Keep this set EMPTY on commit.
  static const Set<String> enabledTags = {};

  static void d(String tag, String message) {
    if (!kDebugMode || !enabledTags.contains(tag)) return;
    developer.log(message, name: tag, level: 500);
  }

  static void w(String tag, String message) {
    developer.log(message, name: tag, level: 900);
  }

  static void e(
    String tag,
    String message, [
    Object? error,
    StackTrace? stackTrace,
  ]) {
    developer.log(
      message,
      name: tag,
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
