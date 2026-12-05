import 'package:flutter/material.dart';

/// FIX: read inherited values in `build` (simplest, always fresh) or in
/// `didChangeDependencies`, which runs after initState AND whenever the
/// inherited value changes (rotation, keyboard, theme switch).
class HeaderFixed extends StatefulWidget {
  const HeaderFixed({super.key});

  @override
  State<HeaderFixed> createState() => _HeaderFixedState();
}

class _HeaderFixedState extends State<HeaderFixed> {
  double topInset = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    topInset = MediaQuery.paddingOf(context).top; // only rebuilds when padding changes
  }

  @override
  Widget build(BuildContext context) => Text('Top inset: $topInset');
}
