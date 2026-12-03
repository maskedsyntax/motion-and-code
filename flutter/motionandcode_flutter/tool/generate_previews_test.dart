import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demo_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Golden tests otherwise substitute Ahem blocks for the app's typography.
    final artifacts = File(Platform.resolvedExecutable).parent.parent.parent;
    for (final font in {
      'Roboto': 'Roboto-Regular.ttf',
      'MaterialIcons': 'MaterialIcons-Regular.otf',
    }.entries) {
      final bytes = await File(
        '${artifacts.path}/material_fonts/${font.value}',
      ).readAsBytes();
      await (FontLoader(
        font.key,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  for (final demo in demoCatalog) {
    testWidgets('poster for ${demo.id.name}', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final boundaryKey = ValueKey('poster-${demo.id.name}');
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundaryKey,
          child: SizedBox(width: 390, height: 844, child: demo.builder()),
        ),
      );
      final captureMilliseconds = switch (demo.id) {
        DemoId.addToCartButton => 1500,
        DemoId.deleteButton => 2350,
        DemoId.morphingPlayButton => 2300,
        DemoId.neonCoast => 6000,
        DemoId.minimapGps => 5200,
        DemoId.yearInSound => 12000,
        DemoId.scrambleText => 7000,
        DemoId.liquidBlobLoader => 2600,
        DemoId.jellyButton => 1060,
        DemoId.portalNavigation => 900,
        DemoId.airdropTransfer => 5100,
        _ => 1800,
      };
      await tester.pump(Duration(milliseconds: captureMilliseconds));

      final filename = demo.previewAsset.split('/').last;
      await expectLater(
        find.byKey(boundaryKey),
        matchesGoldenFile('../assets/previews/$filename'),
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
    });
  }
}
