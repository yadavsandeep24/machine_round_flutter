import 'package:flutter/material.dart';

import 'shared.dart';

/// FIX: dispose everything you create in State: controllers (Text, Scroll,
/// Animation, Page, Tab), FocusNodes, StreamSubscriptions, Timers, and
/// listeners added with addListener. Flutter's leak_tracker can catch the
/// rest in tests.
class OtpSheetFixed extends StatefulWidget {
  const OtpSheetFixed({super.key});

  @override
  State<OtpSheetFixed> createState() => _OtpSheetFixedState();
}

class _OtpSheetFixedState extends State<OtpSheetFixed> {
  final controller = TrackedController();
  final focus = FocusNode();

  @override
  void dispose() {
    controller.dispose();
    focus.dispose();
    super.dispose();
  }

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
