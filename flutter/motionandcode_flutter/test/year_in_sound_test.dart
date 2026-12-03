import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/year_in_sound.dart';

Future<void> _pumpDemo(WidgetTester tester, {bool reduced = false}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(390, 844),
          disableAnimations: reduced,
        ),
        child: const YearInSoundDemo(autoPlay: false),
      ),
    ),
  );
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('wrap-story')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 2400));
}

void main() {
  test('six cards share the loop evenly', () {
    expect(wrapLoopSeconds, 15);
    expect(wrapCardAt(0), 0);
    expect(wrapCardAt(2.6), 1);
    expect(wrapCardAt(12.4), 4);
    expect(wrapCardAt(14.99), 5);
    expect(wrapCardAt(wrapLoopSeconds), 5);
  });

  test('every card opens with a reveal', () {
    for (var card = 0; card < wrapCards; card++) {
      final start = card * wrapCardSeconds;
      expect(wrapRevealAt(start), 0);
      expect(wrapRevealAt(start + wrapRevealSeconds), 1);
    }
  });

  test('counters land on the real totals', () {
    expect(wrapMinutesAt(0), 0);
    expect(wrapMinutesAt(wrapCardSeconds), wrapMinutes);
    expect(wrapPlaysAt(0.5), 0);
    expect(wrapPlaysAt(wrapCardSeconds), wrapPlays);
    expect(wrapGrouped(48213), '48,213');
    expect(wrapGrouped(214), '214');
    expect(wrapGrouped(1000000), '1,000,000');
  });

  testWidgets('tapping walks through the story', (tester) async {
    await _pumpDemo(tester);
    expect(find.byKey(const Key('wrap-card-0')), findsOneWidget);

    await _next(tester);
    expect(find.byKey(const Key('wrap-card-1')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('wrap-minutes'))).data,
      '48,213',
    );

    for (var card = 2; card < wrapCards; card++) {
      await _next(tester);
      expect(find.byKey(Key('wrap-card-$card')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    await _next(tester);
    expect(find.byKey(const Key('wrap-card-0')), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('the story announces which card is showing', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpDemo(tester);
    expect(
      find.bySemanticsLabel(RegExp(r'^Year in sound, card 1 of 6')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('reduced motion cuts between finished cards', (tester) async {
    await _pumpDemo(tester, reduced: true);
    await tester.tap(find.byKey(const Key('wrap-story')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      tester.widget<Text>(find.byKey(const Key('wrap-minutes'))).data,
      '48,213',
    );
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  });
}
