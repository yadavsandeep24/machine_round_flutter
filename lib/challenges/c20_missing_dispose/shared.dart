import 'package:flutter/material.dart';

/// Counts live controllers so the leak is visible (and testable).
class TrackedController extends TextEditingController {
  TrackedController() {
    live++;
  }

  static int live = 0;

  @override
  void dispose() {
    live--;
    super.dispose();
  }
}
