import 'package:flutter/material.dart';

/// FIX (client): track "in flight", disable the button and show progress; the
/// guard is checked synchronously, so even two taps in the same frame send
/// one request. In Bloc use `droppable()`. FIX (server, always): an
/// idempotency key per payment attempt, so a duplicate request can never
/// charge twice.
class PayButtonFixed extends StatefulWidget {
  const PayButtonFixed({required this.pay, super.key});

  final Future<void> Function() pay;

  @override
  State<PayButtonFixed> createState() => _PayButtonFixedState();
}

class _PayButtonFixedState extends State<PayButtonFixed> {
  bool _busy = false;

  Future<void> _onPay() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.pay();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Center(
    child: FilledButton(
      onPressed: _busy ? null : _onPay,
      child: _busy
          ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : const Text('Pay ₹499'),
    ),
  );
}
