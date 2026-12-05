import 'dart:async';

import 'package:flutter/material.dart';

StreamController<int> newPriceControllerBuggy() => StreamController<int>();

/// BUG: "Bad state: Stream has already been listened to". A single-subscription
/// stream (the default StreamController) is given to TWO StreamBuilders: the
/// header badge and the list both listen, and the second one throws.
class PriceTickerBuggy extends StatefulWidget {
  const PriceTickerBuggy({super.key});

  @override
  State<PriceTickerBuggy> createState() => PriceTickerBuggyState();
}

class PriceTickerBuggyState extends State<PriceTickerBuggy> {
  final controller = newPriceControllerBuggy();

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
        stream: controller.stream, // second listener: throws
        builder: (_, s) => Text('Price: ${s.data ?? '-'}'),
      ),
      FilledButton(
        onPressed: () => controller.add(DateTime.now().second),
        child: const Text('Push price'),
      ),
    ],
  );
}
