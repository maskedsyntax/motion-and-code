import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/elastic_toggle.dart';

void main() {
  testWidgets('tap and drag resolve the elastic toggle state', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ElasticToggleDemo(autoPlay: false)),
    );

    expect(find.text('SIGNAL OFF'), findsOneWidget);

    await tester.tap(find.byKey(const Key('elastic-toggle-control')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('SIGNAL ON'), findsOneWidget);

    await tester.drag(
      find.byKey(const Key('elastic-toggle-control')),
      const Offset(-150, 0),
    );
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('SIGNAL OFF'), findsOneWidget);

    await tester.drag(
      find.byKey(const Key('elastic-toggle-control')),
      const Offset(30, 0),
    );
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('SIGNAL OFF'), findsOneWidget);
  });

  testWidgets('toggle exposes its semantic state', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(home: ElasticToggleDemo(autoPlay: false)),
    );

    final node = tester.getSemantics(
      find.byKey(const Key('elastic-toggle-control')),
    );
    expect(node.label, 'Focus signal');
    expect(node.value, 'Off');
    expect(node.flagsCollection.isToggled.toString(), 'Tristate.isFalse');
    handle.dispose();
  });

  testWidgets('reduced motion settles directly without stretch', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: ElasticToggleDemo(autoPlay: false),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('elastic-toggle-control')));
    await tester.pump();
    expect(find.text('SIGNAL ON'), findsOneWidget);
  });
}
