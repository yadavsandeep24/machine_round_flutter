import 'package:flutter/material.dart';

/// BUG: "Looking up a deactivated widget's ancestor is unsafe". The user taps
/// Save, then goes back before the request finishes. The code then uses the
/// screen's `context` (ScaffoldMessenger / Navigator), which no longer exists.
class SaveProfileBuggy extends StatefulWidget {
  const SaveProfileBuggy({required this.save, super.key});

  final Future<void> Function() save;

  @override
  State<SaveProfileBuggy> createState() => SaveProfileBuggyState();
}

class SaveProfileBuggyState extends State<SaveProfileBuggy> {
  /// Exposed so the test can observe the failure.
  Future<void>? pending;

  Future<void> _onSave() async {
    await widget.save();
    // ignore: use_build_context_synchronously (the bug, on purpose)
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
  }

  @override
  Widget build(BuildContext context) => Center(
    child: FilledButton(onPressed: () => pending = _onSave(), child: const Text('Save')),
  );
}
