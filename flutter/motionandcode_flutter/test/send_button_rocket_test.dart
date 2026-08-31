import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/send_button_rocket.dart';

void main() {
  testWidgets('send button launches and delivers the message', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SendButtonRocketDemo(autoPlay: false)),
    );

    expect(find.text('COMPOSED'), findsOneWidget);
    await tester.tap(find.byKey(const Key('send-rocket-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('IN FLIGHT'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1600));
    expect(find.text('DELIVERED'), findsOneWidget);
  });

  testWidgets('send action reports its accessible state', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(home: SendButtonRocketDemo(autoPlay: false)),
    );

    final node = tester.getSemantics(
      find.byKey(const Key('send-rocket-button')),
    );
    expect(node.label, 'Send message');
    expect(node.value, 'COMPOSED');
    handle.dispose();
  });

  testWidgets('reduced motion delivers immediately', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: SendButtonRocketDemo(autoPlay: false),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('send-rocket-button')));
    await tester.pump();
    expect(find.text('DELIVERED'), findsOneWidget);
  });
}
