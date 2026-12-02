import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/jelly_button.dart';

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
        child: const JellyButtonDemo(autoPlay: false),
      ),
    ),
  );
}

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

Future<void> _poke(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('jelly-button')));
  await tester.pump();
}

void main() {
  test('a poke squashes, rebounds and settles back to rest', () {
    const taps = [1.0];
    expect(jellyPoseAt(0.5, taps).squash, 0);
    expect(jellyPoseAt(1.15, taps).squash, greaterThan(0.4));
    expect(jellyPoseAt(1.15, taps).scaleY, lessThan(1));
    expect(jellyPoseAt(1.15, taps).scaleX, greaterThan(1));
    final swings = [
      for (var t = 1.2; t < 2.0; t += 0.02) jellyPoseAt(t, taps).squash,
    ];
    expect(swings.any((s) => s < -0.1), isTrue);
    expect(jellyPoseAt(4.0, taps).squash.abs(), lessThan(0.01));
    expect(jellyPoseAt(4.0, taps).energy, lessThan(0.01));
  });

  test('quick pokes chain into a combo', () {
    const taps = [5.0, 5.32, 5.64];
    expect(jellyComboAt(5.1, taps), 1);
    expect(jellyComboAt(5.4, taps), 2);
    expect(jellyComboAt(5.7, taps), 3);
    expect(jellyStatusAt(5.7, taps), 'JIGGLE COMBO ×3');
    expect(jellyComboAt(5.7, const [3.4, 5.64]), 1);
  });

  test('status follows the poke and calms down', () {
    const taps = [1.0];
    expect(jellyStatusAt(0.5, taps), 'POKE IT');
    expect(jellyStatusAt(1.05, taps), 'SQUISH');
    expect(jellyStatusAt(1.8, taps), 'WOBBLING');
    expect(jellyStatusAt(4.0, taps), 'POKE IT');
  });

  testWidgets('poking the button wobbles it and counts', (tester) async {
    await _pumpDemo(tester);
    expect(_text(tester, 'jelly-status'), 'POKE IT');
    expect(_text(tester, 'jelly-count'), '0');

    await _poke(tester);
    await tester.pump(const Duration(milliseconds: 60));
    expect(_text(tester, 'jelly-status'), 'SQUISH');
    expect(_text(tester, 'jelly-count'), '1');

    await tester.pump(const Duration(milliseconds: 700));
    expect(_text(tester, 'jelly-status'), 'WOBBLING');

    await tester.pump(const Duration(seconds: 3));
    expect(_text(tester, 'jelly-status'), 'POKE IT');
    expect(tester.takeException(), isNull);
  });

  testWidgets('rapid pokes build a combo', (tester) async {
    await _pumpDemo(tester);
    await _poke(tester);
    await tester.pump(const Duration(milliseconds: 250));
    await _poke(tester);
    await tester.pump(const Duration(milliseconds: 250));
    await _poke(tester);
    await tester.pump(const Duration(milliseconds: 50));
    expect(_text(tester, 'jelly-status'), 'JIGGLE COMBO ×3');
    expect(_text(tester, 'jelly-count'), '3');
  });

  testWidgets('the button announces how often it was poked', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpDemo(tester);
    await _poke(tester);
    final node = tester.getSemantics(find.byKey(const Key('jelly-button')));
    expect(node.label, 'Jelly button');
    expect(node.value, '1 pokes');
    handle.dispose();
  });

  testWidgets('reduced motion counts pokes without deforming', (tester) async {
    await _pumpDemo(tester, reduced: true);
    await _poke(tester);
    await tester.pump(const Duration(milliseconds: 100));
    expect(_text(tester, 'jelly-count'), '1');
    expect(tester.takeException(), isNull);
  });
}
