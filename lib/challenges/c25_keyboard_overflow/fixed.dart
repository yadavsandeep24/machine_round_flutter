import 'package:flutter/material.dart';

/// FIX: make forms scrollable (SingleChildScrollView / ListView) so they fit
/// any remaining height, and let the focused field scroll into view.
/// `keyboardDismissBehavior: onDrag` lets users swipe the keyboard away.
/// Don't "fix" it with resizeToAvoidBottomInset: false: the keyboard then
/// simply covers the lower fields.
class AddressFormFixed extends StatelessWidget {
  const AddressFormFixed({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        children: [
          for (final label in ['Name', 'Flat / House', 'Street', 'City', 'PIN code', 'Phone'])
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(decoration: InputDecoration(labelText: label)),
            ),
          FilledButton(onPressed: () {}, child: const Text('Save address')),
        ],
      ),
    ),
  );
}
