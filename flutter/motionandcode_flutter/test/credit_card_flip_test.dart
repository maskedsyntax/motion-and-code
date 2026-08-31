import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/credit_card_flip.dart';

void main() {
  testWidgets('card flips to its back and returns to its front', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: CreditCardFlipDemo(autoPlay: false)),
    );

    expect(find.text('FRONT / ACTIVE'), findsOneWidget);
    expect(find.text('5412  ••••  ••••  2048'), findsOneWidget);

    await tester.tap(find.byKey(const Key('credit-card-flip-target')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('BACK / VERIFIED'), findsOneWidget);
    expect(find.text('AUTHORIZED SIGNATURE'), findsOneWidget);

    await tester.tap(find.byKey(const Key('credit-card-flip-target')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('FRONT / ACTIVE'), findsOneWidget);
  });

  testWidgets('card exposes front and back semantic values', (tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(
      const MaterialApp(home: CreditCardFlipDemo(autoPlay: false)),
    );

    expect(
      tester.getSemantics(find.byKey(const Key('credit-card-flip-target'))),
      matchesSemantics(
        label: 'Credit card',
        value: 'Front',
        hint: 'Tap to flip',
        isButton: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('reduced motion changes faces without perspective animation', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: CreditCardFlipDemo(autoPlay: false),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('credit-card-flip-target')));
    await tester.pump();
    expect(find.text('BACK / VERIFIED'), findsOneWidget);
  });
}
