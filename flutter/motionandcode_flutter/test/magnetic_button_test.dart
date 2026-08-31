import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/magnetic_button.dart';

void main() {
  testWidgets('button follows a drag and springs back', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: MagneticButtonDemo(autoPlay: false)),
    );

    final field = find.byKey(const Key('magnetic-button-field'));
    expect(find.text('RESTING'), findsOneWidget);
    final gesture = await tester.startGesture(tester.getCenter(field));
    await gesture.moveBy(const Offset(90, -45));
    await tester.pump();
    expect(find.text('ATTRACTED'), findsOneWidget);
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('RESTING'), findsOneWidget);
  });

  testWidgets('magnetic field exposes its resting semantic value', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(home: MagneticButtonDemo(autoPlay: false)),
    );

    final node = tester.getSemantics(
      find.byKey(const Key('magnetic-button-field')),
    );
    expect(node.label, 'Magnetic action');
    expect(node.value, 'Resting');
    handle.dispose();
  });

  testWidgets('reduced motion snaps directly to rest', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: MagneticButtonDemo(autoPlay: false),
        ),
      ),
    );

    final field = find.byKey(const Key('magnetic-button-field'));
    final gesture = await tester.startGesture(tester.getCenter(field));
    await gesture.moveBy(const Offset(80, 30));
    await tester.pump();
    expect(find.text('ATTRACTED'), findsOneWidget);
    await gesture.up();
    await tester.pump();
    expect(find.text('RESTING'), findsOneWidget);
  });
}
