import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_form_toolkit/smart_form_toolkit.dart';

class _Controller extends SmartFormController {
  bool get attached => hasListeners;
}

void main() {
  testWidgets('fields unsubscribe when the form controller changes',
      (tester) async {
    final first = _Controller();
    final second = _Controller();
    addTearDown(first.dispose);
    addTearDown(second.dispose);

    Widget form(SmartFormController controller) => MaterialApp(
          home: Scaffold(
            body: SmartForm(
              controller: controller,
              fields: [
                const SmartTextField(name: 'name'),
                const SmartToggleField(name: 'save', label: 'Save'),
                const SmartChoiceField<String>(name: 'choice', options: []),
                SmartSearchableDropdown<String>(
                  name: 'search',
                  search: (_) async => [],
                  itemBuilder: (_, item, selected) => Text(item),
                ),
              ],
            ),
          ),
        );

    await tester.pumpWidget(form(first));
    expect(first.attached, isTrue);
    await tester.pumpWidget(form(second));
    expect(first.attached, isFalse);
    expect(second.attached, isTrue);
    await tester.pumpWidget(const SizedBox());
    expect(second.attached, isFalse);
  });
}
