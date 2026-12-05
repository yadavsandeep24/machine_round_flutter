import 'package:flutter/foundation.dart';

/// Pretend sync service: the server is down.
Future<void> syncNow() async => throw Exception('503 Service Unavailable');

/// Where errors go in production (Crashlytics, Sentry...). Recorded here.
class CrashReporter {
  final List<Object> reported = [];
  void record(Object error) => reported.add(error);
}

/// FIX part 2 (global safety net): route framework errors AND uncaught async
/// errors to crash reporting. Call once in main() before runApp.
void installErrorHandlers(CrashReporter reporter) {
  FlutterError.onError = (details) {
    FlutterError.presentError(details); // keep the red screen / console in debug
    reporter.record(details.exception);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    reporter.record(error);
    return true; // handled: don't crash the isolate
  };
}
