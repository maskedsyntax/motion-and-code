import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionandcode_flutter/demos/delete_button.dart';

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
        child: const DeleteButtonDemo(autoPlay: false),
      ),
    ),
  );
}

String _status(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('delete-status'))).data!;

void main() {
  testWidgets('tapping delete bins the file and offers undo', (tester) async {
    await _pumpDemo(tester);
    expect(_status(tester), 'TAP TO DELETE');

    await tester.tap(find.byKey(const Key('delete-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));
    expect(_status(tester), 'DELETING');

    await tester.pump(const Duration(milliseconds: 2500));
    expect(_status(tester), '1 ITEM MOVED TO TRASH');
    expect(tester.takeException(), isNull);
  });

  testWidgets('undo restores the file and returns to idle', (tester) async {
    await _pumpDemo(tester);
    await tester.tap(find.byKey(const Key('delete-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 4800));
    expect(_status(tester), '1 ITEM MOVED TO TRASH');

    await tester.tap(find.byKey(const Key('delete-undo')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_status(tester), 'RESTORED');

    await tester.pump(const Duration(milliseconds: 2400));
    expect(_status(tester), 'TAP TO DELETE');
  });

  testWidgets('a second tap mid-delete is ignored', (tester) async {
    await _pumpDemo(tester);
    await tester.tap(find.byKey(const Key('delete-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.tap(find.byKey(const Key('delete-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2500));
    expect(_status(tester), '1 ITEM MOVED TO TRASH');
  });

  testWidgets('delete and undo controls are labelled', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpDemo(tester);
    expect(
      tester.getSemantics(find.byKey(const Key('delete-button'))).label,
      'Delete final_FINAL_v7.fig',
    );
    handle.dispose();
  });

  testWidgets('reduced motion still deletes and restores', (tester) async {
    await _pumpDemo(tester, reduced: true);
    await tester.tap(find.byKey(const Key('delete-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 4800));
    expect(_status(tester), '1 ITEM MOVED TO TRASH');
    await tester.tap(find.byKey(const Key('delete-undo')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_status(tester), 'RESTORED');
    expect(tester.takeException(), isNull);
  });
}
