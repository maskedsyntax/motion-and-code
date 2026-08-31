import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:motionandcode_flutter/demos/calculator_ai.dart';

void main() {
  testWidgets('calculator builds and paywalls equals', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const CalculatorApp());
    expect(find.text('Calculator AI+'), findsOneWidget);

    // Type 2 + 2 via keyed keys
    await tester.tap(find.byKey(const ValueKey('k2')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('k+')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('k2')));
    await tester.pump();

    // Press =
    await tester.tap(find.byKey(const ValueKey('k=')));
    await tester.pumpAndSettle();

    // Paywall appears
    expect(find.text('UNLOCK RESULT'), findsOneWidget);
    expect(find.text('UPGRADE NOW'), findsOneWidget);

    // Upgrade
    await tester.tap(find.text('UPGRADE NOW'));
    await tester.pumpAndSettle();

    // Payment sheet
    expect(find.text('Confirm Payment'), findsOneWidget);

    // Tap to pay
    await tester.tap(find.textContaining('Tap to pay'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();

    // Unlocked + wrong answer
    expect(find.text('PRO'), findsOneWidget);
    expect(find.text('5'), findsWidgets);
    expect(find.textContaining('Result may vary'), findsOneWidget);
  });
}
