import 'package:flutter/material.dart';

import 'shared.dart';

/// BUG: "Sync spins forever, and Crashlytics shows nothing". The future is
/// fired and forgotten: no try/catch, no error state, and no global handler,
/// so the failure is lost and the spinner never stops.
class SyncButtonBuggy extends StatefulWidget {
  const SyncButtonBuggy({required this.sync, super.key});

  final Future<void> Function() sync;

  @override
  State<SyncButtonBuggy> createState() => SyncButtonBuggyState();
}

class SyncButtonBuggyState extends State<SyncButtonBuggy> {
  String status = 'Idle';

  /// Exposed so the test can observe the unhandled error.
  Future<void>? pending;

  Future<void> _sync() async {
    setState(() => status = 'Syncing…');
    await widget.sync(); // throws; nothing catches it
    setState(() => status = 'Synced');
  }

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(status),
        FilledButton(onPressed: () => pending = _sync(), child: const Text('Sync now')),
      ],
    ),
  );
}
