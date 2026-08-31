import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demo_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
      await tester.pump(const Duration(milliseconds: 1800));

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
