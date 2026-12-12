import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:machine_round/app.dart';
import 'package:machine_round/core/storage/key_value_store.dart';
import 'package:machine_round/features/theme/theme_cubit.dart';
import 'package:machine_round/features/theme/theme_picker_sheet.dart';

/// The real App (theme wiring included) with a tiny home screen that has the
/// palette button, so the test exercises the whole path.
Future<ThemeCubit> pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final cubit = ThemeCubit(InMemoryStore());
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => Scaffold(
          appBar: AppBar(title: const Text('Home'), actions: const [ThemePickerButton()]),
        ),
      ),
    ],
  );
  await tester.pumpWidget(App(router: router, themeCubit: cubit));
  await tester.pumpAndSettle();
  return cubit;
}

ColorScheme schemeOf(WidgetTester tester) =>
    Theme.of(tester.element(find.text('Home'))).colorScheme;

void main() {
  testWidgets('picking a swatch recolours the whole app', (tester) async {
    final cubit = await pumpApp(tester);
    final before = schemeOf(tester).primary;

    await tester.tap(find.byTooltip('Theme colour'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Teal theme colour'));
    await tester.pumpAndSettle();

    expect(cubit.state.seed.toARGB32(), Colors.teal.toARGB32());
    final after = schemeOf(tester).primary;
    expect(after, isNot(before));
    expect(after, ColorScheme.fromSeed(seedColor: Colors.teal).primary);
  });

  testWidgets('the selected swatch is marked and announced as selected', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Theme colour'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Indigo theme colour')),
      isSemantics(isSelected: true, isButton: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Teal theme colour')),
      isSemantics(isSelected: false),
    );
    Finder checkOn(String name) =>
        find.descendant(of: find.byTooltip(name), matching: find.byIcon(Icons.check));
    expect(checkOn('Indigo'), findsOneWidget);
    expect(checkOn('Teal'), findsNothing);
  });

  testWidgets('dark mode applies app-wide', (tester) async {
    final cubit = await pumpApp(tester);
    await tester.tap(find.byTooltip('Theme colour'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(cubit.state.mode, ThemeMode.dark);
    expect(schemeOf(tester).brightness, Brightness.dark);
  });

  testWidgets('reset restores indigo', (tester) async {
    final cubit = await pumpApp(tester);
    cubit.selectSeed(Colors.red);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Theme colour'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Reset to default'));
    await tester.tap(find.text('Reset to default'));
    await tester.pumpAndSettle();
    expect(cubit.state, const ThemeSettings());
  });

  testWidgets('the sheet works with any ThemeCubit provider', (tester) async {
    final cubit = ThemeCubit(InMemoryStore());
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const Scaffold(body: ThemePickerSheet()),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Purple theme colour'));
    await tester.pump();
    expect(cubit.state.seed.toARGB32(), Colors.deepPurple.toARGB32());
  });
}
