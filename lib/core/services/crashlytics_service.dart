import 'dart:ui' show PlatformDispatcher;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'dart:developer' as developer;

final crashlyticsServiceProvider = Provider<CrashlyticsService>((ref) {
  return CrashlyticsService();
});

class CrashlyticsService {
  Future<void> init() async {
    if (!kDebugMode) {
      FlutterError.onError = (errorDetails) {
        developer.log(
          'Crash: ${errorDetails.exception}',
          name: 'Crashlytics',
          error: errorDetails.exception,
          stackTrace: errorDetails.stack,
        );
      };

      PlatformDispatcher.instance.onError = (error, stack) {
        developer.log(
          'Fatal: $error',
          name: 'Crashlytics',
          error: error,
          stackTrace: stack,
        );
        return true;
      };
    }
  }

  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    bool fatal = false,
  }) async {
    developer.log(
      'Error: $error (fatal: $fatal)',
      name: 'Crashlytics',
      error: error,
      stackTrace: stackTrace,
    );
  }

  Future<void> log(String message) async {
    developer.log(message, name: 'Crashlytics');
  }

  Future<void> setUserIdentifier(String userId) async {
    developer.log('User: $userId', name: 'Crashlytics');
  }

  Future<void> setCustomKey(String key, String value) async {
    developer.log('Key: $key = $value', name: 'Crashlytics');
  }
}
