import 'package:flutter/material.dart';

/// BUG: "the amount field clears itself when the fee updates". A NEW GlobalKey
/// is created on every build. A different key = a different widget identity,
/// so Flutter throws the old subtree (and its State: the typed text, focus,
/// scroll position) away and builds a fresh one.
class TransferFormBuggy extends StatefulWidget {
  const TransferFormBuggy({super.key});

  @override
  State<TransferFormBuggy> createState() => _TransferFormBuggyState();
}

class _TransferFormBuggyState extends State<TransferFormBuggy> {
  int fee = 0;

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>(); // new identity every build
    return Form(
      key: formKey,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(decoration: const InputDecoration(labelText: 'Amount')),
            Text('Fee: ₹$fee'),
            FilledButton(
              onPressed: () => setState(() => fee++),
              child: const Text('Recalculate fee'),
            ),
          ],
        ),
      ),
    );
  }
}
