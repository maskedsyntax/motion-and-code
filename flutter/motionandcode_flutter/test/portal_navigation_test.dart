import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/portal_navigation.dart';

void main() {
  Future<void> mount(
    WidgetTester tester, {
    bool autoPlay = false,
    bool reduced = false,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(390, 844),
            disableAnimations: reduced,
          ),
          child: PortalNavigationDemo(autoPlay: autoPlay),
        ),
      ),
    );
  }

  testWidgets('thumbnail enters destination and return closes portal', (
    tester,
  ) async {
    await mount(tester);
    await tester.tap(find.byKey(const ValueKey('portal-thumbnail')));
    await tester.pumpAndSettle();
    expect(find.text('YOU HAVE ARRIVED'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('portal-return')));
    await tester.pumpAndSettle();
    expect(find.text('YOU HAVE ARRIVED'), findsNothing);
    expect(find.byKey(const ValueKey('portal-enter')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('autoplay visits coast and completes loop', (tester) async {
    await mount(tester, autoPlay: true);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('YOU HAVE ARRIVED'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 3900));
    expect(find.text('YOU HAVE ARRIVED'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('replay starts a full visit with autoplay disabled', (
    tester,
  ) async {
    await mount(tester);
    await tester.tap(find.byTooltip('Replay journey'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('YOU HAVE ARRIVED'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.byKey(const ValueKey('portal-enter')), findsOneWidget);
  });
  testWidgets('reduced motion keeps idle and navigation instant', (
    tester,
  ) async {
    await mount(tester, autoPlay: true, reduced: true);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('YOU HAVE ARRIVED'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('portal-enter')));
    await tester.pump();
    expect(find.text('YOU HAVE ARRIVED'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('portal-return')));
    await tester.pump();
    expect(find.text('YOU HAVE ARRIVED'), findsNothing);
  });
}
