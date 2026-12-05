import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_round/challenges/c14_full_size_images/buggy.dart';
import 'package:machine_round/challenges/c14_full_size_images/fixed.dart';

ImageProvider firstProvider(WidgetTester tester) =>
    tester.widget<Image>(find.byType(Image).first).image;

void main() {
  testWidgets('buggy: images are decoded at full resolution', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: PhotoGridBuggy())));
    expect(firstProvider(tester), isA<NetworkImage>());
  });

  testWidgets('fixed: images are decoded at tile size × device pixel ratio', (tester) async {
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: PhotoGridFixed())));
    final provider = firstProvider(tester);
    expect(provider, isA<ResizeImage>());
    expect((provider as ResizeImage).width, 360);
  });
}
