import 'package:budget_app/core/platform/keyboard_dismiss.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<FocusNode> pumpField(WidgetTester tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(MaterialApp(
      home: DismissKeyboardOnTapOutside(
        child: Scaffold(
          body: ListView(children: [
            TextField(focusNode: focus, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
            const SizedBox(height: 2000),
          ]),
        ),
      ),
    ));
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(focus.hasFocus, isTrue);
    return focus;
  }

  testWidgets('iPhone: a tap outside the field hides the keyboard, scrolling does not', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final focus = await pumpField(tester);

    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pump();
    expect(focus.hasFocus, isTrue);

    await tester.tapAt(const Offset(400, 500));
    await tester.pump();
    expect(focus.hasFocus, isFalse);
  });

  testWidgets('Android keeps the system behaviour: a tap outside keeps the keyboard', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final focus = await pumpField(tester);

    await tester.tapAt(const Offset(400, 500));
    await tester.pump();
    expect(focus.hasFocus, isTrue);
  });
}
