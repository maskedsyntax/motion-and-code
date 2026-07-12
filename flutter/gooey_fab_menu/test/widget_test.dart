import 'package:flutter_test/flutter_test.dart';
import 'package:gooey_fab_menu/main.dart';

void main() {
  testWidgets('Gooey FAB menu smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const GooeyFabMenuApp());

    // Verify that the title and key elements are loaded.
    expect(find.text('GOOEY FAB MENU'), findsOneWidget);
  });
}
