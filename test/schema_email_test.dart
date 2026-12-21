import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_form_toolkit/smart_form_toolkit.dart';

void main() {
  testWidgets('schema email validation supports aliases and long domains', (
    tester,
  ) async {
    final controller = SmartFormController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormBuilder(
            controller: controller,
            schema: const [
              {
                'type': 'email',
                'name': 'contact',
                'validation': {'email': true, 'emailError': 'Check address'},
              },
            ],
          ),
        ),
      ),
    );
    final field = tester.widget<SmartTextField>(find.byType(SmartTextField));
    Future<void> check(String value, String? expected) async {
      await tester.enterText(find.byType(EditableText), value);
      await tester.pump(field.debounce);
      await tester.pump();
      expect(controller.getValue('contact'), value);
      expect(controller.getError('contact'), expected, reason: value);
    }

    await check('name@example.com', null);
    await check('name+inbox@example.com', null);
    await check('name@sub.example.technology', null);
    await check('name@', 'Check address');
    await check('name@example..com', 'Check address');
    await check('bad address@example.org', 'Check address');
    await check('', null);
  });
}
