import 'package:flutter/material.dart';

/// FIX: after every `await`, check `context.mounted` (for a State,
/// `mounted`) before using the context. Or capture what you need BEFORE the
/// await (`final messenger = ScaffoldMessenger.of(context);`). The
/// `use_build_context_synchronously` lint flags this bug.
class SaveProfileFixed extends StatefulWidget {
  const SaveProfileFixed({required this.save, super.key});

  final Future<void> Function() save;

  @override
  State<SaveProfileFixed> createState() => SaveProfileFixedState();
}

class SaveProfileFixedState extends State<SaveProfileFixed> {
  Future<void>? pending;

  Future<void> _onSave() async {
    await widget.save();
    if (!mounted) return; // the user already left
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
  }

  @override
  Widget build(BuildContext context) => Center(
    child: FilledButton(onPressed: () => pending = _onSave(), child: const Text('Save')),
  );
}
