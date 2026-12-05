import 'package:flutter/material.dart';

import 'shared.dart';

/// FIX part 1 (local): catch where you can act on it: show an error state with
/// Retry, and still report it. Part 2 (global): `installErrorHandlers` in
/// shared.dart catches whatever slips through. Lints: `unawaited_futures`,
/// `discarded_futures`.
class SyncButtonFixed extends StatefulWidget {
  const SyncButtonFixed({required this.sync, required this.reporter, super.key});

  final Future<void> Function() sync;
  final CrashReporter reporter;

  @override
  State<SyncButtonFixed> createState() => SyncButtonFixedState();
}

class SyncButtonFixedState extends State<SyncButtonFixed> {
  String status = 'Idle';
  Future<void>? pending;

  Future<void> _sync() async {
    setState(() => status = 'Syncing…');
    try {
      await widget.sync();
      if (mounted) setState(() => status = 'Synced');
    } catch (error) {
      widget.reporter.record(error);
      if (mounted) setState(() => status = 'Sync failed. Tap to retry.');
    }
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
