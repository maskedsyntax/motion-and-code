import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/holographic_card.dart';

void main() {
  testWidgets('Holographic card smoke test', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const Holographic3DCardApp());

    // Verify that the title and key elements are loaded.
    expect(find.text('CREATOR PASS'), findsOneWidget);
    expect(find.text('MOTION & CODE'), findsOneWidget);
  });
}
