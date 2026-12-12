import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/core/storage/key_value_store.dart';
import 'package:machine_round/features/theme/theme_cubit.dart';

void main() {
  test('defaults to indigo and the system mode', () {
    final cubit = ThemeCubit(InMemoryStore());
    expect(cubit.state.seed.toARGB32(), Colors.indigo.toARGB32());
    expect(cubit.state.mode, ThemeMode.system);
  });

  test('choices are saved and restored after a restart', () async {
    final store = InMemoryStore();
    ThemeCubit(store)
      ..selectSeed(Colors.teal)
      ..selectMode(ThemeMode.dark);
    final restarted = ThemeCubit(store);
    expect(restarted.state.seed.toARGB32(), Colors.teal.toARGB32());
    expect(restarted.state.mode, ThemeMode.dark);
  });

  test('corrupt or unknown stored values fall back to the defaults', () async {
    final store = InMemoryStore();
    await store.setString('theme_settings_v1', '{not json');
    expect(ThemeCubit(store).state, const ThemeSettings());
    await store.setString('theme_settings_v1', '{"seed":"red","mode":"neon"}');
    expect(ThemeCubit(store).state, const ThemeSettings());
  });

  test('selecting the current value emits nothing', () async {
    final cubit = ThemeCubit(InMemoryStore());
    final emitted = <ThemeSettings>[];
    final sub = cubit.stream.listen(emitted.add);
    cubit.selectSeed(Colors.indigo);
    cubit.selectMode(ThemeMode.system);
    await Future<void>.delayed(Duration.zero);
    expect(emitted, isEmpty);
    await sub.cancel();
  });

  test('reset goes back to the defaults', () {
    final cubit = ThemeCubit(InMemoryStore())
      ..selectSeed(Colors.pink)
      ..reset();
    expect(cubit.state, const ThemeSettings());
  });
}
