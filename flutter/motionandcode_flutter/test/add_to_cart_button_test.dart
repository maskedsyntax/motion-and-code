import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/add_to_cart_button.dart';

void main() {
  testWidgets('tap launches, updates badge, and resets for another purchase', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: AddToCartButtonDemo(autoPlay: false)),
    );
    expect(find.text('READY WHEN YOU ARE'), findsOneWidget);
    await tester.tap(find.byKey(const Key('add-cart-button')));
    await tester.pump();
    expect(find.text('ON ITS WAY'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2100));
    expect(find.text('ADDED TO YOUR BAG'), findsOneWidget);
    expect(find.text('ADD AGAIN'), findsOneWidget);
    await tester.tap(find.byKey(const Key('add-cart-button')));
    await tester.pump();
    expect(find.text('ON ITS WAY'), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
    expect(find.text('READY WHEN YOU ARE'), findsOneWidget);
  });
  testWidgets('reduced motion adds immediately and exposes cart count', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: AddToCartButtonDemo(autoPlay: false),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('add-cart-button')));
    await tester.pump();
    expect(find.text('ADDED TO YOUR BAG'), findsOneWidget);
    final node = tester.getSemantics(find.byKey(const Key('add-cart-button')));
    expect(node.value, '1 item in cart');
    await tester.pump(const Duration(seconds: 9));
    expect(find.text('ADDED TO YOUR BAG'), findsOneWidget);
    handle.dispose();
  });
  testWidgets('autoplay repeats its eight second purchase loop', (
    tester,
  ) async {
    await tester.pumpWidget(const AddToCartButtonApp());
    await tester.pump(const Duration(milliseconds: 3300));
    expect(find.text('ADDED TO YOUR BAG'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 4700));
    expect(find.text('READY WHEN YOU ARE'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 3300));
    expect(find.text('ADDED TO YOUR BAG'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('fits a compact portrait viewport', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: AddToCartButtonDemo(autoPlay: false)),
    );
    expect(tester.takeException(), isNull);
  });
}
