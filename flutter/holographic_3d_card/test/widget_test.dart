import 'package:flutter_test/flutter_test.dart';
import 'package:holographic_3d_card/main.dart';

void main() {
  testWidgets('Holographic card smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const Holographic3DCardApp());

    // Verify that the title and key elements are loaded.
    expect(find.text('CREATOR PASS'), findsOneWidget);
    expect(find.text('MOTION & CODE'), findsOneWidget);
  });
}
