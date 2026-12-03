import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/scramble_text.dart';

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
        child: const ScrambleTextDemo(autoPlay: false),
      ),
    ),
  );
}

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

String _word(WidgetTester tester) => tester
    .widget<Text>(find.byKey(const Key('scramble-word')))
    .textSpan!
    .toPlainText();

void main() {
  test('each word locks in on its beat', () {
    expect(scrambleTextAt(2.0).trim(), 'LOADING');
    expect(scrambleTextAt(4.3).trim(), 'DECRYPTING');
    expect(scrambleTextAt(7.0), '@aftaab.dev');
    for (final t in [2.0, 4.3, 7.0]) {
      expect(scrambleStatusAt(t), 'LOCKED');
    }
  });

  test('the loop starts and ends as noise', () {
    for (final t in [0.0, 0.1, 7.9]) {
      expect(scrambleCellsAt(t).any((c) => c.locked), isFalse);
      expect(scrambleStatusAt(t), 'NO SIGNAL');
    }
  });

  test('scrambling is deterministic and keeps its width', () {
    expect(scrambleStatusAt(2.8), 'DECODING');
    expect(scrambleTextAt(2.8), scrambleTextAt(2.8));
    expect(scrambleTextAt(2.8), hasLength(scrambleWidth));
    expect(scrambleTextAt(2.8), isNot(scrambleTextAt(2.85)));
  });

  test('letters lock from left to right', () {
    for (var beat = 0; beat < 3; beat++) {
      for (var cell = 1; cell < scrambleWidth; cell++) {
        expect(
          scrambleLockTime(beat, cell),
          greaterThan(scrambleLockTime(beat, cell - 1)),
        );
      }
    }
  });

  test('the old word holds until the sweep reaches it', () {
    final cells = scrambleCellsAt(scrambleBeats[1].start + 0.01);
    expect(cells.first.locked, isFalse);
    expect(cells.last.locked, isTrue);
  });

  testWidgets('tapping plays the decode', (tester) async {
    await _pumpDemo(tester);
    expect(_text(tester, 'scramble-status'), 'NO SIGNAL');

    await tester.tap(find.byKey(const Key('scramble-scene')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(_text(tester, 'scramble-status'), 'DECODING');

    await tester.pump(const Duration(milliseconds: 1400));
    expect(_text(tester, 'scramble-status'), 'LOCKED');
    expect(_word(tester).trim(), 'LOADING');
    expect(_text(tester, 'scramble-step'), '1 / 3');
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  });

  testWidgets('screen readers hear the word, not the noise', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpDemo(tester);
    await tester.tap(find.byKey(const Key('scramble-scene')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    final node = tester.getSemantics(find.byKey(const Key('scramble-scene')));
    expect(node.label, 'Scrambled text');
    expect(node.value, 'LOADING');
    handle.dispose();
    await tester.pumpAndSettle();
  });

  testWidgets('reduced motion swaps words without scrambling', (tester) async {
    await _pumpDemo(tester, reduced: true);
    await tester.tap(find.byKey(const Key('scramble-scene')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_word(tester).trim(), 'LOADING');
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  });
}
