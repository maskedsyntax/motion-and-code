import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/liquid_blob_loader.dart';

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
        child: const LiquidBlobLoaderDemo(autoPlay: false),
      ),
    ),
  );
}

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

bool _separated(Blob a, Blob b) =>
    (a.center - b.center).distance > a.radius + b.radius + 8;

void main() {
  test('blobs start and end merged inside the core', () {
    for (final t in [0.0, blobMergeT + 0.1, blobLoopSeconds]) {
      final field = blobFieldAt(t);
      final core = field.first;
      for (final blob in field.skip(1)) {
        expect(
          blob.center.distance + blob.radius,
          lessThanOrEqualTo(core.radius),
        );
      }
    }
  });

  test('while loading, some blobs split off and others stay attached', () {
    for (var t = 1.5; t < 5.5; t += 0.25) {
      final field = blobFieldAt(t);
      final satellites = [for (var i = 1; i < field.length; i += 2) field[i]];
      expect(satellites.where((s) => _separated(field.first, s)), isNotEmpty);
      expect(satellites.where((s) => !_separated(field.first, s)), isNotEmpty);
    }
  });

  test('the loop is seamless', () {
    final a = blobFieldAt(0);
    final b = blobFieldAt(blobLoopSeconds);
    for (var i = 0; i < a.length; i++) {
      expect((a[i].center - b[i].center).distance, lessThan(0.01));
      expect((a[i].radius - b[i].radius).abs(), lessThan(0.01));
    }
    expect(blobProgressAt(0), 0);
    expect(blobProgressAt(blobLoopSeconds), lessThan(0.01));
  });

  test('progress only climbs while loading', () {
    var last = 0.0;
    for (var t = 0.0; t <= blobLoadEndT; t += 0.05) {
      final p = blobProgressAt(t);
      expect(p, greaterThanOrEqualTo(last - 1e-9));
      last = p;
    }
    expect(blobProgressAt(blobLoadEndT), 1);
  });

  test('status walks through the beats', () {
    expect(blobStatusAt(0.1), 'WARMING UP');
    expect(blobStatusAt(1.2), 'SPLITTING');
    expect(blobStatusAt(3.2), 'MERGING');
    expect(blobStatusAt(5.5), 'ALMOST LIQUID');
    expect(blobStatusAt(6.3), 'POURING');
    expect(blobStatusAt(7.0), 'READY');
    expect(blobStatusAt(7.8), 'AGAIN');
    expect(blobCheckAt(7.2), 1);
    expect(blobCheckAt(5.0), 0);
  });

  testWidgets('tapping runs one full load', (tester) async {
    await _pumpDemo(tester);
    expect(_text(tester, 'blob-percent'), '0%');
    expect(_text(tester, 'blob-status'), 'WARMING UP');

    await tester.tap(find.byKey(const Key('blob-loader')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(_text(tester, 'blob-status'), 'MERGING');

    await tester.pump(const Duration(milliseconds: 4000));
    expect(_text(tester, 'blob-status'), 'READY');
    expect(_text(tester, 'blob-percent'), '100%');
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  });

  testWidgets('the loader announces its progress', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpDemo(tester);
    final node = tester.getSemantics(find.byKey(const Key('blob-loader')));
    expect(node.label, 'Liquid blob loader');
    expect(node.value, '0 percent');
    handle.dispose();
  });

  testWidgets('reduced motion keeps the goo still but still loads', (
    tester,
  ) async {
    await _pumpDemo(tester, reduced: true);
    await tester.tap(find.byKey(const Key('blob-loader')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 7));
    expect(_text(tester, 'blob-status'), 'READY');
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  });
}
