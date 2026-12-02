import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/morphing_play_button.dart';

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
        child: const MorphingPlayButtonDemo(autoPlay: false),
      ),
    ),
  );
}

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

Future<void> _tapAndSettle(WidgetTester tester, Duration wait) async {
  await tester.tap(find.byKey(const Key('morph-play-button')));
  await tester.pump();
  await tester.pump(wait);
}

void main() {
  test('every beat morphs from the glyph before it', () {
    expect(glyphAt(0.5).to, PlayGlyph.play);
    expect(glyphAt(1.3).from, PlayGlyph.play);
    expect(glyphAt(1.3).to, PlayGlyph.pause);
    expect(glyphAt(3.3).to, PlayGlyph.stop);
    expect(glyphAt(4.7).to, PlayGlyph.rewind);
    expect(glyphAt(6.1).from, PlayGlyph.rewind);
    expect(glyphAt(6.1).to, PlayGlyph.play);
    expect(glyphAt(7.9).morph, 1);
  });

  test('progress plays, holds, then rewinds to zero', () {
    expect(progressAt(1.0), 0);
    expect(progressAt(2.2), greaterThan(0));
    expect(progressAt(3.5), progressAt(4.5));
    expect(progressAt(5.9), 0);
  });

  testWidgets('taps walk through play, pause, stop and rewind', (tester) async {
    await _pumpDemo(tester);
    expect(_text(tester, 'play-label'), 'PLAY');
    expect(_text(tester, 'play-state'), 'READY');

    await _tapAndSettle(tester, const Duration(milliseconds: 1000));
    expect(_text(tester, 'play-label'), 'PAUSE');
    expect(_text(tester, 'play-state'), 'NOW PLAYING');
    expect(_text(tester, 'play-clock'), isNot(startsWith('0:00')));

    await _tapAndSettle(tester, const Duration(milliseconds: 1600));
    expect(_text(tester, 'play-label'), 'STOP');
    expect(_text(tester, 'play-state'), 'PAUSED');

    await _tapAndSettle(tester, const Duration(milliseconds: 1600));
    expect(_text(tester, 'play-label'), 'REWIND');
    expect(_text(tester, 'play-clock'), startsWith('0:00'));

    await _tapAndSettle(tester, const Duration(milliseconds: 2100));
    expect(_text(tester, 'play-label'), 'PLAY');
    expect(_text(tester, 'play-state'), 'READY');

    // And round again.
    await _tapAndSettle(tester, const Duration(milliseconds: 500));
    expect(_text(tester, 'play-label'), 'PAUSE');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the button announces its action and position', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpDemo(tester);
    final node = tester.getSemantics(
      find.byKey(const Key('morph-play-button')),
    );
    expect(node.label, 'PLAY');
    expect(node.value, '0:00 of 3:34');
    handle.dispose();
  });

  testWidgets('reduced motion swaps glyphs without morphing', (tester) async {
    await _pumpDemo(tester, reduced: true);
    await _tapAndSettle(tester, const Duration(milliseconds: 200));
    expect(_text(tester, 'play-label'), 'PAUSE');
    expect(tester.takeException(), isNull);
  });
}
