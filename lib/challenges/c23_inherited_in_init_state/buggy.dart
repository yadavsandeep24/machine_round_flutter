import 'package:flutter/material.dart';

/// BUG: "`dependOnInheritedWidgetOfExactType<MediaQuery>()` was called before
/// initState() completed". Inherited widgets (Theme, MediaQuery, Bloc via
/// context.watch, Localizations) can't be read in initState: the element is
/// not yet wired into the tree, and changes later would be missed anyway.
class HeaderBuggy extends StatefulWidget {
  const HeaderBuggy({super.key});

  @override
  State<HeaderBuggy> createState() => _HeaderBuggyState();
}

class _HeaderBuggyState extends State<HeaderBuggy> {
  late double topInset;

  @override
  void initState() {
    super.initState();
    topInset = MediaQuery.of(context).padding.top;
  }

  @override
  Widget build(BuildContext context) => Text('Top inset: $topInset');
}
