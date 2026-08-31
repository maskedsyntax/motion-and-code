import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/runway_cut.dart';

void main() {
  testWidgets('Runway Cut renders its editorial opening', (tester) async {
    await tester.pumpWidget(const RunwayCutApp());

    expect(find.byKey(const Key('runway-cut-canvas')), findsOneWidget);
    expect(find.text('RUNWAY CUT'), findsOneWidget);
    expect(find.text('DIGITAL LOOKBOOK'), findsOneWidget);
    expect(find.text('LOOK 03'), findsOneWidget);
  });

  testWidgets('look assembles, reaches payoff, and replays', (tester) async {
    await tester.pumpWidget(const RunwayCutApp());
    await tester.pump(const Duration(milliseconds: 6500));

    final payoff = tester.widget<Opacity>(
      find.byKey(const Key('fashion-payoff-opacity')),
    );
    expect(payoff.opacity, greaterThan(0.9));
    expect(find.text('DRESS LOUD.'), findsOneWidget);

    await tester.tap(find.byType(RunwayCutScene));
    await tester.pump();
    final progress = tester.widget<LinearProgressIndicator>(
      find.byKey(const Key('runway-loop-progress')),
    );
    expect(progress.value, lessThan(0.02));
  });
}
