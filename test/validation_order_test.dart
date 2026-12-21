import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_form_toolkit/smart_form_toolkit.dart';

void main() {
  const delay = Duration(milliseconds: 50);
  late SmartFormController controller;
  late Completer<String?> slow;

  setUp(() {
    controller = SmartFormController();
  });

  Widget form(SmartFormController owner) => MaterialApp(
    home: Scaffold(
      body: SmartForm(
        controller: owner,
        fields: [
          SmartTextField(
            name: 'name',
            debounce: delay,
            validator: (value) => value == 'Jo' ? slow.future : null,
          ),
        ],
      ),
    ),
  );

  testWidgets('older validation cannot overwrite a newer result', (
    tester,
  ) async {
    slow = Completer<String?>();
    await tester.pumpWidget(form(controller));
    await tester.enterText(find.byType(EditableText), 'Jo');
    await tester.pump(delay);
    await tester.enterText(find.byType(EditableText), 'John');
    await tester.pump(delay);
    slow.complete('Too short');
    await tester.pump();
    await tester.pump();
    expect(controller.getValue('name'), 'John');
    expect(controller.getError('name'), isNull);
  });

  testWidgets('a pending edit stays with its original controller', (
    tester,
  ) async {
    final replacement = SmartFormController();
    slow = Completer<String?>();
    await tester.pumpWidget(form(controller));
    await tester.enterText(find.byType(EditableText), 'John');
    await tester.pumpWidget(form(replacement));
    await tester.pump(delay);
    expect(replacement.values, isEmpty);
  });

  testWidgets('a late error cannot leak into the next form', (tester) async {
    final replacement = SmartFormController();
    slow = Completer<String?>();
    await tester.pumpWidget(form(controller));
    await tester.enterText(find.byType(EditableText), 'Jo');
    await tester.pump(delay);
    await tester.pumpWidget(form(replacement));
    slow.complete('Too short');
    await tester.pump();
    await tester.pump();
    expect(replacement.errors, isEmpty);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
