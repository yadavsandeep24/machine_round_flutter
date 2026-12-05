import 'package:material_ui/material_ui.dart';

ThemeData buildTheme(Brightness brightness) => ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo, brightness: brightness),
  useMaterial3: true,
);
