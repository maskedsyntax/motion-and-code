import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/elastic_swipe.dart';

void main() {
  testWidgets('Elastic swipe menu smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ElasticSwipeActionApp());

    // Verify that the title and key elements are loaded.
    expect(find.text('ELASTIC SWIPE MENU'), findsOneWidget);
    expect(find.text('Render Vector Metaballs'), findsOneWidget);
  });
}
