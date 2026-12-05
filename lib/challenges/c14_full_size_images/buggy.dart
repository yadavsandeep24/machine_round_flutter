import 'package:flutter/material.dart';

final kPhotoUrls = [for (var i = 10; i < 40; i++) 'https://picsum.photos/id/$i/2000/2000'];

/// SLOW / CRASH: "the photo grid uses 1 GB of memory and crashes on old
/// phones". Each 2000×2000 photo is decoded at FULL size (2000*2000*4 bytes =
/// 16 MB) to be shown in a 120-point thumbnail.
class PhotoGridBuggy extends StatelessWidget {
  const PhotoGridBuggy({super.key});

  @override
  Widget build(BuildContext context) => GridView.builder(
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 120),
    itemCount: kPhotoUrls.length,
    itemBuilder: (_, i) => Image.network(
      kPhotoUrls[i],
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined),
    ),
  );
}
