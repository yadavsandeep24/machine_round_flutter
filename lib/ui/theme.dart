import 'package:flutter/material.dart';

/// Builds the app theme from one seed colour; Material 3 derives the full
/// light or dark colour scheme from it.
ThemeData buildTheme(Brightness brightness, {Color seed = Colors.indigo}) => ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: brightness),
  useMaterial3: true,
);
