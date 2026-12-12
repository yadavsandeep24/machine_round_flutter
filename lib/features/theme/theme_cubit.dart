import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/storage/key_value_store.dart';

/// One named seed colour. Material 3 derives the whole colour scheme (primary,
/// containers, surfaces, light and dark variants) from this single colour.
class PaletteColor {
  const PaletteColor(this.name, this.color);
  final String name;
  final Color color;
}

const kThemePalette = <PaletteColor>[
  PaletteColor('Indigo', Colors.indigo),
  PaletteColor('Blue', Colors.blue),
  PaletteColor('Teal', Colors.teal),
  PaletteColor('Green', Colors.green),
  PaletteColor('Lime', Colors.lime),
  PaletteColor('Amber', Colors.amber),
  PaletteColor('Orange', Colors.deepOrange),
  PaletteColor('Red', Colors.red),
  PaletteColor('Pink', Colors.pink),
  PaletteColor('Purple', Colors.deepPurple),
  PaletteColor('Brown', Colors.brown),
  PaletteColor('Blue grey', Colors.blueGrey),
];

class ThemeSettings extends Equatable {
  const ThemeSettings({this.seed = Colors.indigo, this.mode = ThemeMode.system});

  final Color seed;
  final ThemeMode mode;

  ThemeSettings copyWith({Color? seed, ThemeMode? mode}) =>
      ThemeSettings(seed: seed ?? this.seed, mode: mode ?? this.mode);

  Map<String, Object> toJson() => {'seed': seed.toARGB32(), 'mode': mode.name};

  /// Unknown or corrupt values fall back to the defaults instead of crashing.
  factory ThemeSettings.fromJson(Map<String, dynamic> json) {
    final seed = json['seed'];
    final mode = ThemeMode.values.where((m) => m.name == json['mode']);
    return ThemeSettings(
      seed: seed is int ? Color(seed) : Colors.indigo,
      mode: mode.isEmpty ? ThemeMode.system : mode.first,
    );
  }

  @override
  List<Object?> get props => [seed.toARGB32(), mode];
}

/// App-wide theme state, provided above MaterialApp. Read synchronously from
/// storage at start-up so the first frame already uses the saved colour
/// (no flash of the default theme).
class ThemeCubit extends Cubit<ThemeSettings> {
  ThemeCubit(this._store) : super(_load(_store));

  static const _key = 'theme_settings_v1';
  final KeyValueStore _store;

  static ThemeSettings _load(KeyValueStore store) {
    final raw = store.getString(_key);
    if (raw == null) return const ThemeSettings();
    try {
      return ThemeSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      return const ThemeSettings();
    }
  }

  void selectSeed(Color seed) => _save(state.copyWith(seed: seed));

  void selectMode(ThemeMode mode) => _save(state.copyWith(mode: mode));

  void reset() => _save(const ThemeSettings());

  void _save(ThemeSettings next) {
    if (next == state) return;
    emit(next);
    _store.setString(_key, jsonEncode(next.toJson()));
  }
}
