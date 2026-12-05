import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps [action] while recording every FlutterError (layout overflows, build
/// assertions) instead of failing the test, then restores the handler.
Future<List<String>> collectFlutterErrors(
  WidgetTester tester,
  Future<void> Function() action,
) async {
  final errors = <String>[];
  final original = FlutterError.onError;
  FlutterError.onError = (details) => errors.add(details.exceptionAsString());
  try {
    await action();
  } finally {
    FlutterError.onError = original;
  }
  return errors;
}
