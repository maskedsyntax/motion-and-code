import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/neon_coast.dart';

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
        child: const NeonCoastDemo(autoPlay: false),
      ),
    ),
  );
}

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

void main() {
  test('loading climbs to full, then resets for the loop', () {
    var last = 0.0;
    for (var t = 0.0; t <= coastLoadEndT; t += 0.05) {
      final p = coastProgressAt(t);
      expect(p, greaterThanOrEqualTo(last - 1e-9));
      last = p;
    }
    expect(coastProgressAt(coastLoadEndT), 1);
    expect(coastProgressAt(0), 0);
    expect(coastProgressAt(coastLoopSeconds), 0);
  });

  test('traffic and palms loop seamlessly', () {
    for (var car = 0; car < coastCars; car++) {
      expect(
        coastCarAt(car, 0),
        closeTo(coastCarAt(car, coastLoopSeconds) % 1, 1e-9),
      );
    }
    for (var palm = 0; palm < 3; palm++) {
      expect(
        coastSwayAt(palm, 0),
        closeTo(coastSwayAt(palm, coastLoopSeconds), 1e-9),
      );
    }
  });

  test('status reads the load', () {
    expect(coastStatusAt(4), 'LOADING');
    expect(coastStatusAt(9.1), 'READY');
    expect(coastStatusAt(9.6), 'STARTING');
  });

  testWidgets('tapping runs one full load', (tester) async {
    await _pumpDemo(tester);
    expect(_text(tester, 'coast-percent'), '0%');
    await tester.tap(find.byKey(const Key('coast-scene')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 9100));
    expect(_text(tester, 'coast-status'), 'READY');
    expect(_text(tester, 'coast-percent'), '100%');
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  });

  testWidgets('the loader announces its progress', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpDemo(tester);
    expect(find.bySemanticsLabel(RegExp('^Loading')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('reduced motion holds the scene still', (tester) async {
    await _pumpDemo(tester, reduced: true);
    await tester.tap(find.byKey(const Key('coast-scene')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  });
}
