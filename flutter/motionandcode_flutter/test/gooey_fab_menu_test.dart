import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/gooey_fab_menu.dart';

void main() {
  testWidgets('Gooey FAB menu smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const GooeyFabMenuApp());

    // Verify that the title and key elements are loaded.
    expect(find.text('GOOEY FAB MENU'), findsOneWidget);
  });
}
