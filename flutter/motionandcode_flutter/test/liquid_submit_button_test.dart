import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/liquid_submit_button.dart';

void main() {
  testWidgets('liquid submit fills and resolves to sent', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: LiquidSubmitButtonDemo(autoPlay: false)),
    );

    expect(find.text('READY'), findsOneWidget);
    await tester.tap(find.byKey(const Key('liquid-submit-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('SENDING'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1400));
    expect(find.text('SENT'), findsOneWidget);
  });

  testWidgets('repeat taps cannot restart an active submission', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: LiquidSubmitButtonDemo(autoPlay: false)),
    );

    await tester.tap(find.byKey(const Key('liquid-submit-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('liquid-submit-button')));
    await tester.pump(const Duration(milliseconds: 1900));
    expect(find.text('SENT'), findsOneWidget);
  });

  testWidgets('reduced motion completes immediately', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: LiquidSubmitButtonDemo(autoPlay: false),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('liquid-submit-button')));
    await tester.pump();
    expect(find.text('SENT'), findsOneWidget);
  });
}
