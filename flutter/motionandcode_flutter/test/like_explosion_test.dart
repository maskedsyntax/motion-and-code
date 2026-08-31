import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/like_explosion.dart';

void main() {
  testWidgets('heart toggles with a complete particle burst', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: LikeExplosionDemo(autoPlay: false)),
    );

    expect(find.text('TAP THE HEART'), findsOneWidget);
    await tester.tap(find.byKey(const Key('like-explosion-button')));
    await tester.pump();
    expect(find.text('LOVE SENT'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1600));

    await tester.tap(find.byKey(const Key('like-explosion-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 550));
    expect(find.text('TAP THE HEART'), findsOneWidget);
  });

  testWidgets('heart exposes toggled semantics', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(home: LikeExplosionDemo(autoPlay: false)),
    );

    await tester.tap(find.byKey(const Key('like-explosion-button')));
    await tester.pump();
    final node = tester.getSemantics(
      find.byKey(const Key('like-explosion-button')),
    );
    expect(node.label, 'Like');
    expect(node.value, 'Liked');
    expect(node.flagsCollection.isToggled.toString(), 'Tristate.isTrue');
    handle.dispose();
  });

  testWidgets('reduced motion toggles without a burst delay', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: LikeExplosionDemo(autoPlay: false),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('like-explosion-button')));
    await tester.pump();
    expect(find.text('LOVE SENT'), findsOneWidget);
  });
}
