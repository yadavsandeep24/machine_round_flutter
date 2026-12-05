import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c30_unhandled_async_errors/buggy.dart';
import 'package:machine_round/challenges/c30_unhandled_async_errors/fixed.dart';
import 'package:machine_round/challenges/c30_unhandled_async_errors/shared.dart';

void main() {
  testWidgets('buggy: the error escapes and the status is stuck on Syncing', (tester) async {
    final server = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SyncButtonBuggy(sync: () => server.future)),
      ),
    );
    await tester.tap(find.text('Sync now'));
    final pending = tester.state<SyncButtonBuggyState>(find.byType(SyncButtonBuggy)).pending!;
    final escaped = expectLater(pending, throwsException); // nothing in the app handles it
    server.completeError(Exception('503 Service Unavailable'));
    await escaped;
    await tester.pump();
    expect(find.text('Syncing…'), findsOneWidget); // stuck
  });

  testWidgets('fixed: error state with retry, and the error is reported', (tester) async {
    final reporter = CrashReporter();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SyncButtonFixed(sync: syncNow, reporter: reporter),
        ),
      ),
    );
    await tester.tap(find.text('Sync now'));
    await tester.pump();
    expect(find.text('Sync failed. Tap to retry.'), findsOneWidget);
    expect(reporter.reported, hasLength(1));
  });

  test('global handlers send framework and async errors to the reporter', () {
    final originalFlutter = FlutterError.onError;
    final originalPlatform = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = originalFlutter;
      PlatformDispatcher.instance.onError = originalPlatform;
    });
    final reporter = CrashReporter();
    installErrorHandlers(reporter);
    FlutterError.presentError = (_) {}; // keep test output quiet
    FlutterError.onError!(FlutterErrorDetails(exception: StateError('framework')));
    final handled = PlatformDispatcher.instance.onError!(Exception('async'), StackTrace.empty);
    expect(handled, isTrue);
    expect(reporter.reported, hasLength(2));
    FlutterError.presentError = FlutterError.dumpErrorToConsole;
  });
}
