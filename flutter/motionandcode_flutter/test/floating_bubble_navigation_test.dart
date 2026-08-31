import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/floating_bubble_navigation.dart';

void main() {
  testWidgets('carrier orb selects all destinations and supports retargeting', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(home: FloatingBubbleNavigationDemo(autoPlay: false)),
    );

    expect(find.byKey(const Key('floating-carrier-orb')), findsOneWidget);
    expect(find.byKey(const ValueKey('bubble-page-home')), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('bubble-tab-1')));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.tap(find.byKey(const ValueKey('bubble-tab-3')));
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.byKey(const ValueKey('bubble-page-profile')), findsWidgets);
    expect(find.text('STUDIO / ACTIVE'), findsWidgets);
  });

  testWidgets('selected destination is exposed semantically', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(home: FloatingBubbleNavigationDemo(autoPlay: false)),
    );

    final semantics = tester.getSemantics(
      find.byKey(const ValueKey('bubble-tab-0')),
    );
    expect(semantics.label, contains('Home'));
    expect(semantics.flagsCollection.isSelected.toString(), 'Tristate.isTrue');
    handle.dispose();
  });

  testWidgets('reduced motion selects a destination immediately', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: FloatingBubbleNavigationDemo(autoPlay: false),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('bubble-tab-2')));
    await tester.pump();
    expect(find.text('COLLECTION / 12'), findsWidgets);
  });
}
