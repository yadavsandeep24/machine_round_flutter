import 'package:flutter/material.dart';

import 'di/locator.dart';
import 'ui/theme.dart';
import 'views/products_screen.dart';

void main() {
  setupLocator();
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key, this.home});

  /// Tests can pass their own home screen.
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Machine Round',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: home ?? const ProductsScreen(),
    );
  }
}
