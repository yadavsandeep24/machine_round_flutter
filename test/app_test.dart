import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:machine_round/app.dart';
import 'package:machine_round/core/storage/key_value_store.dart';
import 'package:machine_round/features/theme/theme_cubit.dart';

void main() {
  testWidgets('app renders an injected router', (tester) async {
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, __) => const Text('home'))],
    );
    await tester.pumpWidget(App(router: router, themeCubit: ThemeCubit(InMemoryStore())));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });
}
