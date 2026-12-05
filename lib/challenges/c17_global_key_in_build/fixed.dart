import 'package:flutter/material.dart';

/// FIX: create keys (and controllers) ONCE, as State fields. Use GlobalKeys
/// sparingly: they are global identities and cost more than ValueKey/ObjectKey.
class TransferFormFixed extends StatefulWidget {
  const TransferFormFixed({super.key});

  @override
  State<TransferFormFixed> createState() => _TransferFormFixedState();
}

class _TransferFormFixedState extends State<TransferFormFixed> {
  final _formKey = GlobalKey<FormState>();
  int fee = 0;

  @override
  Widget build(BuildContext context) => Form(
    key: _formKey,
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
