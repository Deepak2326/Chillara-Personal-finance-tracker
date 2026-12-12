import 'package:flutter/foundation.dart';

/// Simple logger utility for development
class Logger {
  static void log(String message, {String? tag}) {
    if (kDebugMode) {
      final timestamp = DateTime.now().toIso8601String();
      final tagPrefix = tag != null ? '[$tag] ' : '';
      debugPrint('[$timestamp] $tagPrefix$message');
    }
  }

  static void error(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    if (kDebugMode) {
      final timestamp = DateTime.now().toIso8601String();
      final tagPrefix = tag != null ? '[$tag] ' : '';
      debugPrint('[$timestamp] ${tagPrefix}ERROR: $message');
      if (error != null) {
        debugPrint('Error details: $error');
      }
      if (stackTrace != null) {
        debugPrint('Stack trace: $stackTrace');
      }
    }
  }

  static void info(String message, {String? tag}) {
    log('INFO: $message', tag: tag);
  }

  static void warning(String message, {String? tag}) {
    log('WARNING: $message', tag: tag);
  }
}
