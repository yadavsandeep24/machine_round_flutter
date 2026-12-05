import 'package:flutter/material.dart';

import 'shared.dart';

/// BUG: "memory grows every time the OTP sheet opens". The controller and
/// focus node are created in State but never disposed: their listeners and
/// native resources (IME connection, focus tree entry) leak on every visit.
class OtpSheetBuggy extends StatefulWidget {
  const OtpSheetBuggy({super.key});

  @override
  State<OtpSheetBuggy> createState() => _OtpSheetBuggyState();
}

class _OtpSheetBuggyState extends State<OtpSheetBuggy> {
  final controller = TrackedController();
  final focus = FocusNode();

  // No dispose(): the leak.

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: TextField(
      controller: controller,
      focusNode: focus,
      decoration: const InputDecoration(labelText: 'OTP'),
    ),
  );
}
