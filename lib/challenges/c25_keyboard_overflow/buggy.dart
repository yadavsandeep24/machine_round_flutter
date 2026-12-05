import 'package:flutter/material.dart';

/// BUG: "Bottom overflowed by 180 pixels" when the keyboard opens on the
/// address form. Scaffold shrinks the body by the keyboard height
/// (resizeToAvoidBottomInset), but a plain Column can't shrink or scroll.
class AddressFormBuggy extends StatelessWidget {
  const AddressFormBuggy({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(16),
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
