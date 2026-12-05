import 'package:flutter/material.dart';

import 'buggy.dart' show kPhotoUrls;

/// FAST: decode at display size with `cacheWidth` (physical pixels =
/// logical size × devicePixelRatio). 120 pt × 3 = 360 px wide: about 0.5 MB
/// instead of 16 MB per image. Add `cached_network_image` for a disk cache.
class PhotoGridFixed extends StatelessWidget {
  const PhotoGridFixed({super.key});

  static const double tile = 120;

  @override
  Widget build(BuildContext context) {
    final px = (tile * MediaQuery.devicePixelRatioOf(context)).round();
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: tile),
      itemCount: kPhotoUrls.length,
      itemBuilder: (_, i) => Image.network(
        kPhotoUrls[i],
        fit: BoxFit.cover,
        cacheWidth: px,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined),
      ),
    );
  }
}
