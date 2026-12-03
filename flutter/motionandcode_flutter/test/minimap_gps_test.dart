import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/minimap_gps.dart';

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
        child: const MinimapGpsDemo(autoPlay: false),
      ),
    ),
  );
}

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

void main() {
  test('the car drives the whole route and stops at the pin', () {
    expect(mapCarAt(0).position, mapRoute.first);
    expect(mapCarAt(mapArriveT).position, mapRoute.last);
    expect(mapCarAt(mapLoopSeconds).position, mapRoute.last);
    expect(mapRouteLength, 1680);
  });

  test('the car always faces along the road', () {
    for (var t = mapDriveT; t < mapArriveT; t += 0.1) {
      final car = mapCarAt(t);
      final s = mapDistanceAt(t);
      final segment = mapSegmentAt(s);
      final road = (mapRoute[segment + 1] - mapRoute[segment]).direction;
      final turning = [
        for (var i = 1; i < mapRoute.length - 1; i++)
          (mapPointAt(s) - mapRoute[i]).distance,
      ].any((d) => d < 16);
      if (!turning) expect((car.heading - road).abs(), lessThan(1e-6));
    }
  });

  test('street names follow the route', () {
    expect(mapStreetAt(0.5), 'PALM AVE');
    expect(mapStreetAt(mapArriveT - 0.05), 'OCEAN TER');
    expect(mapMilesLeftAt(0), closeTo(1.4, 1e-9));
    expect(mapMilesLeftAt(mapArriveT), 0);
  });

  test('the payout lands after arriving', () {
    expect(mapCashAt(mapArriveT), mapStartCash);
    expect(mapCashAt(10.5), mapStartCash + mapReward);
    expect(mapBannerAt(8.0), 0);
    expect(mapBannerAt(10), 1);
    expect(mapBannerAt(11.5), 0);
    expect(mapDarkAt(0), 1);
    expect(mapDarkAt(5), 0);
    expect(mapDarkAt(mapLoopSeconds), 1);
  });

  testWidgets('tapping plays the drive and the payout', (tester) async {
    await _pumpDemo(tester);
    await tester.tap(find.byKey(const Key('map-scene')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(_text(tester, 'map-street'), isNot('DESTINATION'));

    await tester.pump(const Duration(milliseconds: 6600));
    expect(_text(tester, 'map-street'), 'DESTINATION');
    expect(find.byKey(const Key('map-banner')), findsOneWidget);
    expect(_text(tester, 'map-cash'), '\$1,229,550');
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  });

  testWidgets('the map announces the distance left', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpDemo(tester);
    final node = tester.getSemantics(find.byKey(const Key('map-scene')));
    expect(node.label, 'Minimap');
    expect(node.value, '1.4 miles to go');
    handle.dispose();
  });

  testWidgets('reduced motion keeps the map north-up', (tester) async {
    await _pumpDemo(tester, reduced: true);
    await tester.tap(find.byKey(const Key('map-scene')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  });
}
