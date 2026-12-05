import 'dart:async';

import 'package:flutter/material.dart';

StreamController<int> newPriceControllerFixed() => StreamController<int>.broadcast();

/// FIX: use a broadcast stream when several widgets listen
/// (`StreamController.broadcast()` or `stream.asBroadcastStream()`).
/// Remember a broadcast stream does NOT replay old events to late listeners:
/// keep the latest value in state (or a BehaviorSubject-like cache) if a
/// new listener must see it immediately.
class PriceTickerFixed extends StatefulWidget {
  const PriceTickerFixed({super.key});

  @override
  State<PriceTickerFixed> createState() => PriceTickerFixedState();
}

class PriceTickerFixedState extends State<PriceTickerFixed> {
  final controller = newPriceControllerFixed();

  @override
  void dispose() {
    controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      StreamBuilder<int>(
        stream: controller.stream,
        builder: (_, s) => Text('Badge: ${s.data ?? '-'}'),
      ),
      StreamBuilder<int>(
        stream: controller.stream,
        builder: (_, s) => Text('Price: ${s.data ?? '-'}'),
      ),
      FilledButton(
        onPressed: () => controller.add(DateTime.now().second),
        child: const Text('Push price'),
      ),
    ],
  );
}
