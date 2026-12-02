import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demo_catalog.dart';
import 'package:motionandcode_flutter/main.dart';

void main() {
  test('catalog has 25 unique demos ordered newest first', () {
    expect(demoCatalog, hasLength(25));
    expect(demoCatalog.first.id, DemoId.deleteButton);
    expect(demoCatalog.first.number, 25);
    expect(demoCatalog.last.id, DemoId.dynamicIsland);
    expect(demoCatalog.last.number, 1);
    expect(demoCatalog.map((demo) => demo.id).toSet(), hasLength(25));
    expect(demoCatalog.map((demo) => demo.routeName).toSet(), hasLength(25));
  });

  testWidgets('gallery lists demos and opens a fresh player', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MotionAndCodeFlutterApp());
    expect(find.byKey(const Key('demo-gallery')), findsOneWidget);
    expect(find.byKey(const Key('gallery-title')), findsOneWidget);
    expect(find.text('Delete Button'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('demo-card-deleteButton')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.byKey(const ValueKey('demo-player-deleteButton')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('gallery-back-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('demo-gallery')), findsOneWidget);
  });

  for (final id in [
    DemoId.deleteButton,
    DemoId.airdropTransfer,
    DemoId.portalNavigation,
    DemoId.addToCartButton,
  ]) {
    testWidgets('gallery opens and closes ${id.name}', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MotionAndCodeFlutterApp());
      final card = find.byKey(ValueKey('demo-card-${id.name}'));
      await tester.ensureVisible(card);
      await tester.tap(card);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(ValueKey('demo-player-${id.name}')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const Key('gallery-back-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('demo-gallery')), findsOneWidget);
    });
  }
}
