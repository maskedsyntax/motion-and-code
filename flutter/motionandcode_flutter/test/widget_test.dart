import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demo_catalog.dart';
import 'package:motionandcode_flutter/main.dart';

void main() {
  test('catalog has 21 unique demos ordered newest first', () {
    expect(demoCatalog, hasLength(21));
    expect(demoCatalog.first.id, DemoId.holdToConfirmButton);
    expect(demoCatalog.first.number, 21);
    expect(demoCatalog.last.id, DemoId.dynamicIsland);
    expect(demoCatalog.last.number, 1);
    expect(demoCatalog.map((demo) => demo.id).toSet(), hasLength(21));
    expect(demoCatalog.map((demo) => demo.routeName).toSet(), hasLength(21));
  });

  testWidgets('gallery lists demos and opens a fresh player', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MotionAndCodeFlutterApp());
    expect(find.byKey(const Key('demo-gallery')), findsOneWidget);
    expect(find.byKey(const Key('gallery-title')), findsOneWidget);
    expect(find.text('Hold to Confirm'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('demo-card-holdToConfirmButton')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.byKey(const ValueKey('demo-player-holdToConfirmButton')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('gallery-back-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('demo-gallery')), findsOneWidget);
  });
}
