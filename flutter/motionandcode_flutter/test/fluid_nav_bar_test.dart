import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/fluid_nav_bar.dart';

void main() {
  testWidgets('Fluid navigation bar smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FluidNavBarApp());

    // Verify that the title and key elements are loaded.
    expect(find.text('FLUID NAVIGATION'), findsOneWidget);
    expect(find.text('OVERVIEW'), findsOneWidget);
  });
}
