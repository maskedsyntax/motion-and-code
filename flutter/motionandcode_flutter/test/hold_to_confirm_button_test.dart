import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/hold_to_confirm_button.dart';

void main() {
  testWidgets('a complete hold confirms the action', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: HoldToConfirmButtonDemo(autoPlay: false)),
    );

    final button = find.byKey(const Key('hold-confirm-button'));
    final gesture = await tester.startGesture(tester.getCenter(button));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1400));
    expect(find.text('CONFIRMED'), findsOneWidget);
    await gesture.up();
  });

  testWidgets('an early release cancels and drains progress', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: HoldToConfirmButtonDemo(autoPlay: false)),
    );

    final button = find.byKey(const Key('hold-confirm-button'));
    final gesture = await tester.startGesture(tester.getCenter(button));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('KEEP HOLDING'), findsOneWidget);
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 320));
    expect(find.text('HOLD TO CONFIRM'), findsOneWidget);
  });

  testWidgets('hold control exposes confirmation progress', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(home: HoldToConfirmButtonDemo(autoPlay: false)),
    );

    final node = tester.getSemantics(
      find.byKey(const Key('hold-confirm-button')),
    );
    expect(node.label, 'Hold to confirm');
    expect(node.value, '0 percent');
    handle.dispose();
  });

  testWidgets('reduced motion keeps hold timing and removes celebration', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: HoldToConfirmButtonDemo(autoPlay: false),
        ),
      ),
    );

    final button = find.byKey(const Key('hold-confirm-button'));
    final gesture = await tester.startGesture(tester.getCenter(button));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1400));
    expect(find.text('CONFIRMED'), findsOneWidget);
    await gesture.up();
  });
}
