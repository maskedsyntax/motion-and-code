import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/airdrop_transfer.dart';

void main() {
  testWidgets('manual transfer delivers the photo and can replay', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: AirDropTransferDemo(autoPlay: false)),
    );
    expect(find.text('Ready to share'), findsOneWidget);
    await tester.tap(find.byKey(const Key('airdrop-transfer-button')));
    await tester.pump();
    expect(find.text('Sending to Maya'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Delivered'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Delivered'), findsOneWidget);
    await tester.tap(find.byKey(const Key('airdrop-transfer-button')));
    await tester.pump();
    expect(find.text('Sending to Maya'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('dragging the photo onto a friend sends it to them', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: AirDropTransferDemo(autoPlay: false)),
    );
    final scene = tester.getRect(
      find.byKey(const Key('airdrop-transfer-scene')),
    );
    final scale = math.min(scene.width / 340, scene.height / 440);
    final origin =
        scene.topLeft +
        Offset(
          (scene.width - 340 * scale) / 2,
          (scene.height - 440 * scale) / 2,
        );
    Offset stage(double x, double y) => origin + Offset(x, y) * scale;

    final gesture = await tester.startGesture(stage(170, 330));
    for (var i = 1; i <= 10; i++) {
      await gesture.moveTo(
        Offset.lerp(stage(170, 330), stage(62, 150), i / 10)!,
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.text('Release to send'), findsOneWidget);
    await gesture.up();
    await tester.pump();
    expect(find.text('Sending to Leo'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Leo saved Alpine light'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a missed drop springs back to ready', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AirDropTransferDemo(autoPlay: false)),
    );
    final scene = tester.getCenter(
      find.byKey(const Key('airdrop-transfer-scene')),
    );
    final rect = tester.getRect(
      find.byKey(const Key('airdrop-transfer-scene')),
    );
    final start = Offset(scene.dx, rect.top + rect.height * 330 / 440);
    await tester.dragFrom(start, const Offset(0, 40));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Ready to share'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('autoplay returns to the starting state at eight seconds', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AirDropTransferDemo()));
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Delivered'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Ready to share'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('reduced motion transfers immediately with accessible feedback', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: AirDropTransferDemo(autoPlay: false),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('airdrop-transfer-button')));
    await tester.pump();
    expect(find.text('Delivered'), findsOneWidget);
    expect(find.bySemanticsLabel('Replay photo transfer'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    handle.dispose();
  });
}
